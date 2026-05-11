from __future__ import annotations

import asyncio
from typing import Any

from app.models.schemas import HospitalDetail, HospitalSummary
from app.services.departments import departments_for_symptoms
from app.services.hira_service import HiraService
from app.services.kakao_service import KakaoService
from app.services.non_payment_service import NonPaymentFeeService


class HospitalNotFoundError(Exception):
    pass


class HospitalService:
    def __init__(self) -> None:
        self.kakao_service = KakaoService()
        self.hira_service = HiraService()
        self.non_payment_service = NonPaymentFeeService()
        self._details_by_id: dict[str, HospitalDetail] = {}
        self._raw_by_id: dict[str, dict[str, Any]] = {}
        self._symptoms_by_id: dict[str, list[str]] = {}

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
        pricing_results, fee_item_results = await asyncio.gather(
            asyncio.gather(
                *(
                    self.hira_service.get_price_range_for_hospital(
                        hospital_name=raw["name"],
                        department=raw["department"],
                    )
                    for raw in raw_hospitals
                )
            ),
            asyncio.gather(
                *(
                    self.non_payment_service.get_fee_items_for_hospital(
                        hira_ykiho=raw.get("hira_ykiho"),
                        department=raw["department"],
                        symptoms=symptoms,
                    )
                    for raw in raw_hospitals
                )
            ),
        )

        for raw, pricing, fee_items in zip(raw_hospitals, pricing_results, fee_item_results):
            min_price, max_price, price_source = self._display_pricing(
                pricing=pricing,
                fee_items=fee_items,
            )
            detail = HospitalDetail(
                id=raw["id"],
                name=raw["name"],
                distance=raw["distance"],
                department=raw["department"],
                min_price=min_price,
                max_price=max_price,
                price_source=price_source,
                data_source=raw.get("data_source", "fallback"),
                address=raw["address"],
                phone=raw["phone"],
                lat=raw["lat"],
                lng=raw["lng"],
                languages=["ko", "en"],
                fee_items=fee_items,
                opening_hours=raw.get("opening_hours", "09:00 - 18:00"),
                price_range=self._format_price_range(
                    min_price,
                    max_price,
                ),
            )
            self._details_by_id[detail.id] = detail
            self._raw_by_id[detail.id] = raw.copy()
            self._symptoms_by_id[detail.id] = list(symptoms)
            enriched.append(HospitalSummary(**detail.model_dump()))

        if sort == "price":
            return sorted(enriched, key=lambda item: (item.min_price, item.distance))
        return sorted(enriched, key=lambda item: (item.distance, item.min_price))

    async def get_hospital(self, hospital_id: str) -> HospitalDetail:
        detail = self._details_by_id.get(hospital_id)
        if detail is None:
            raise HospitalNotFoundError(hospital_id)

        raw = self._raw_by_id.get(hospital_id, {})
        symptoms = self._symptoms_by_id.get(hospital_id, [])
        fee_items = await self.non_payment_service.get_all_fee_items_for_hospital(
            hira_ykiho=raw.get("hira_ykiho"),
            department=detail.department,
            symptoms=symptoms,
        )
        if not fee_items:
            return detail

        min_price, max_price, price_source = self._display_pricing(
            pricing={
                "min_price": detail.min_price,
                "max_price": detail.max_price,
                "price_source": detail.price_source,
            },
            fee_items=fee_items,
        )
        return HospitalDetail(
            **{
                **detail.model_dump(),
                "fee_items": fee_items,
                "min_price": min_price,
                "max_price": max_price,
                "price_source": price_source,
                "price_range": self._format_price_range(min_price, max_price),
            }
        )

    def _format_price_range(self, min_price: int, max_price: int) -> str:
        return f"{min_price:,} ~ {max_price:,} KRW"

    def _display_pricing(
        self,
        *,
        pricing: dict[str, int | str],
        fee_items: list[dict[str, Any]],
    ) -> tuple[int, int, str]:
        actual_prices = self._prices_from_fee_items(
            fee_items,
            source="hira_non_payment",
        )
        if actual_prices:
            return min(actual_prices), max(actual_prices), "hira_non_payment"

        guide_prices = self._prices_from_fee_items(
            fee_items,
            source="department_guide",
        )
        if guide_prices:
            return (
                min(guide_prices),
                max(guide_prices),
                str(pricing["price_source"]),
            )

        return (
            int(pricing["min_price"]),
            int(pricing["max_price"]),
            str(pricing["price_source"]),
        )

    def _prices_from_fee_items(
        self,
        fee_items: list[dict[str, Any]],
        *,
        source: str,
    ) -> list[int]:
        prices: list[int] = []
        for item in fee_items:
            if item.get("source") != source:
                continue
            for key in ("current_price", "min_price", "max_price"):
                value = item.get(key)
                if value is not None:
                    prices.append(int(value))
        return prices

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
