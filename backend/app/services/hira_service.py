from __future__ import annotations

import hashlib
from dataclasses import dataclass
from difflib import SequenceMatcher
from typing import Any
from xml.etree import ElementTree

import httpx

from app.core.config import settings
from app.services.departments import (
    DENTISTRY,
    DEPARTMENT_HIRA_CODES,
    DERMATOLOGY,
    ENT,
    INTERNAL_MEDICINE,
    OPHTHALMOLOGY,
)
from app.services.pricing_service import get_department_price_range


@dataclass(frozen=True)
class HiraPriceRecord:
    hospital_name: str
    department: str
    min_price: int
    max_price: int


MOCK_HIRA_PRICE_RECORDS = (
    HiraPriceRecord("Seoul Travel Dental", DENTISTRY, 12000, 28000),
    HiraPriceRecord("Myeongdong Global Clinic", INTERNAL_MEDICINE, 9000, 22000),
    HiraPriceRecord("City Hall Eye Clinic", OPHTHALMOLOGY, 12000, 33000),
    HiraPriceRecord("Jongno Skin Clinic", DERMATOLOGY, 16000, 38000),
    HiraPriceRecord("Seoul Friendly ENT", ENT, 11000, 24000),
)


class HiraService:
    async def search_hospitals(
        self,
        *,
        lat: float,
        lng: float,
        departments: list[str],
        radius_m: int,
    ) -> list[dict[str, Any]]:
        if not settings.hira_api_key:
            return []

        hospitals: list[dict[str, Any]] = []
        endpoint = f"{settings.hira_endpoint.rstrip('/')}/getHospBasisList"

        try:
            timeout = httpx.Timeout(45.0, connect=10.0)
            async with httpx.AsyncClient(timeout=timeout) as client:
                for department in departments:
                    department_code = DEPARTMENT_HIRA_CODES.get(department)
                    if department_code is None:
                        continue

                    response = await client.get(
                        endpoint,
                        params={
                            "ServiceKey": settings.hira_api_key,
                            "pageNo": "1",
                            "numOfRows": "10",
                            "xPos": str(lng),
                            "yPos": str(lat),
                            "radius": str(radius_m),
                            "dgsbjtCd": department_code,
                        },
                    )
                    response.raise_for_status()
                    hospitals.extend(
                        self._parse_hospital_basis_list(
                            xml_text=response.content.decode("utf-8", errors="replace"),
                            department=department,
                        )
                    )
        except (httpx.HTTPError, ElementTree.ParseError):
            return []

        return self._deduplicate_hospitals(hospitals)

    async def get_price_range_for_hospital(
        self,
        *,
        hospital_name: str,
        department: str,
    ) -> dict[str, int | str]:
        match = self._find_best_match(hospital_name=hospital_name, department=department)
        if match is not None:
            return {
                "min_price": match.min_price,
                "max_price": match.max_price,
                "price_source": "matched_hira",
            }

        min_price, max_price = get_department_price_range(department)
        return {
            "min_price": min_price,
            "max_price": max_price,
            "price_source": "department_average",
        }

    async def get_department_price_range(self, department: str) -> dict[str, int | str]:
        min_price, max_price = get_department_price_range(department)
        return {
            "min_price": min_price,
            "max_price": max_price,
            "price_source": "department_average",
        }

    def _parse_hospital_basis_list(
        self,
        *,
        xml_text: str,
        department: str,
    ) -> list[dict[str, Any]]:
        root = ElementTree.fromstring(xml_text)
        result_code = root.findtext("./header/resultCode")
        if result_code != "00":
            return []

        hospitals: list[dict[str, Any]] = []
        for item in root.findall("./body/items/item"):
            name = self._text(item, "yadmNm")
            lat = self._float_text(item, "YPos")
            lng = self._float_text(item, "XPos")
            if not name or lat is None or lng is None:
                continue

            ykiho = self._text(item, "ykiho")
            distance_m = self._float_text(item, "distance") or 0.0
            hospitals.append(
                {
                    "id": f"hira-{self._stable_id(ykiho or name)}",
                    "name": name,
                    "address": self._text(item, "addr") or "Address not available",
                    "phone": self._text(item, "telno") or "Phone not available",
                    "lat": lat,
                    "lng": lng,
                    "distance": round(distance_m / 1000, 1),
                    "department": department,
                    "opening_hours": "09:00 - 18:00",
                    "data_source": "hira",
                    "hosp_url": self._text(item, "hospUrl"),
                    "hira_ykiho": ykiho,
                }
            )
        return hospitals

    def _deduplicate_hospitals(
        self,
        hospitals: list[dict[str, Any]],
    ) -> list[dict[str, Any]]:
        unique: dict[str, dict[str, Any]] = {}
        for hospital in hospitals:
            existing = unique.get(hospital["id"])
            if existing is None or hospital["distance"] < existing["distance"]:
                unique[hospital["id"]] = hospital
        return list(unique.values())

    def find_hospital_match(
        self,
        *,
        hospital_name: str,
        candidates: list[dict[str, Any]],
    ) -> dict[str, Any] | None:
        normalized_name = self._normalize(hospital_name)
        best_hospital: dict[str, Any] | None = None
        best_score = 0.0

        for candidate in candidates:
            score = SequenceMatcher(
                None,
                normalized_name,
                self._normalize(candidate["name"]),
            ).ratio()
            if score > best_score:
                best_score = score
                best_hospital = candidate

        if best_score >= 0.72:
            return best_hospital
        return None

    def _find_best_match(
        self,
        *,
        hospital_name: str,
        department: str,
    ) -> HiraPriceRecord | None:
        normalized_name = self._normalize(hospital_name)
        candidates = [
            record
            for record in MOCK_HIRA_PRICE_RECORDS
            if record.department == department
        ]
        best_record: HiraPriceRecord | None = None
        best_score = 0.0

        for record in candidates:
            score = SequenceMatcher(
                None,
                normalized_name,
                self._normalize(record.hospital_name),
            ).ratio()
            if score > best_score:
                best_score = score
                best_record = record

        if best_score >= 0.72:
            return best_record
        return None

    def _stable_id(self, value: str) -> str:
        digest = hashlib.sha1(value.encode("utf-8")).hexdigest()
        return digest[:16]

    def _text(self, item: ElementTree.Element, tag: str) -> str:
        return (item.findtext(tag) or "").strip()

    def _float_text(self, item: ElementTree.Element, tag: str) -> float | None:
        value = self._text(item, tag)
        if not value:
            return None
        try:
            return float(value)
        except ValueError:
            return None

    def _normalize(self, value: str) -> str:
        return "".join(char.lower() for char in value if char.isalnum())
