from __future__ import annotations

import asyncio
from typing import Any

from app.models.schemas import HospitalDetail, HospitalSummary
from app.services.departments import departments_for_symptoms
from app.services.hira_service import HiraService
from app.services.kakao_service import KakaoService


class HospitalNotFoundError(Exception):
    pass


class HospitalService:
    def __init__(self) -> None:
        self.kakao_service = KakaoService()
        self.hira_service = HiraService()
        self._details_by_id: dict[str, HospitalDetail] = {}

    async def list_hospitals(
        self,
        *,
        lat: float,
        lng: float,
        symptoms: list[str],
        sort: str = "distance",
        radius_km: int = 3,
    ) -> list[HospitalSummary]:
        departments = departments_for_symptoms(symptoms)
        radius_m = radius_km * 1000
        hira_hospitals, kakao_hospitals = await asyncio.gather(
            self.hira_service.search_hospitals(
                lat=lat,
                lng=lng,
                departments=departments,
                radius_m=radius_m,
            ),
            self.kakao_service.search_hospitals(
                lat=lat,
                lng=lng,
                departments=departments,
                radius_m=radius_m,
            ),
        )
        raw_hospitals = self._merge_hospital_sources(
            hira_hospitals=hira_hospitals,
            kakao_hospitals=kakao_hospitals,
        )

        enriched: list[HospitalSummary] = []
        for raw in raw_hospitals:
            pricing = await self.hira_service.get_price_range_for_hospital(
                hospital_name=raw["name"],
                department=raw["department"],
            )
            detail = HospitalDetail(
                id=raw["id"],
                name=raw["name"],
                distance=raw["distance"],
                department=raw["department"],
                min_price=int(pricing["min_price"]),
                max_price=int(pricing["max_price"]),
                price_source=str(pricing["price_source"]),
                data_source=raw.get("data_source", "fallback"),
                address=raw["address"],
                phone=raw["phone"],
                lat=raw["lat"],
                lng=raw["lng"],
                languages=["ko", "en"],
                opening_hours=raw.get("opening_hours", "09:00 - 18:00"),
                price_range=self._format_price_range(
                    int(pricing["min_price"]),
                    int(pricing["max_price"]),
                ),
            )
            self._details_by_id[detail.id] = detail
            enriched.append(HospitalSummary(**detail.model_dump()))

        if sort == "price":
            return sorted(enriched, key=lambda item: (item.min_price, item.distance))
        return sorted(enriched, key=lambda item: (item.distance, item.min_price))

    async def get_hospital(self, hospital_id: str) -> HospitalDetail:
        detail = self._details_by_id.get(hospital_id)
        if detail is None:
            raise HospitalNotFoundError(hospital_id)
        return detail

    def _format_price_range(self, min_price: int, max_price: int) -> str:
        return f"{min_price:,} ~ {max_price:,} KRW"

    def _merge_hospital_sources(
        self,
        *,
        hira_hospitals: list[dict[str, Any]],
        kakao_hospitals: list[dict[str, Any]],
    ) -> list[dict[str, Any]]:
        if not hira_hospitals:
            return kakao_hospitals

        merged = [hospital.copy() for hospital in hira_hospitals]
        for kakao_hospital in kakao_hospitals:
            if kakao_hospital.get("data_source") == "fallback":
                continue

            match = self.hira_service.find_hospital_match(
                hospital_name=kakao_hospital["name"],
                candidates=merged,
            )
            if match is None:
                merged.append(kakao_hospital)
                continue

            if kakao_hospital.get("phone") and match.get("phone") == "Phone not available":
                match["phone"] = kakao_hospital["phone"]
            match["distance"] = min(match["distance"], kakao_hospital["distance"])
            match["data_source"] = "merged"

        return merged
