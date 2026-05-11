from __future__ import annotations

import math

import httpx

from app.core.config import settings
from app.services.departments import (
    DEPARTMENT_KEYWORDS,
    DENTISTRY,
    DERMATOLOGY,
    ENT,
    INTERNAL_MEDICINE,
    OPHTHALMOLOGY,
    ORTHOPEDICS,
)


HOSPITAL_WORD = "\ubcd1\uc6d0"


class KakaoService:
    base_url = "https://dapi.kakao.com/v2/local/search/keyword.json"

    async def search_hospitals(
        self,
        *,
        lat: float,
        lng: float,
        departments: list[str],
        radius_m: int,
    ) -> list[dict]:
        if not settings.kakao_rest_api_key:
            return self._fallback_hospitals(lat=lat, lng=lng, departments=departments)

        headers = {"Authorization": f"KakaoAK {settings.kakao_rest_api_key}"}
        hospitals: list[dict] = []

        try:
            async with httpx.AsyncClient(timeout=2.0) as client:
                for department in departments:
                    keyword = DEPARTMENT_KEYWORDS.get(department, [department])[0]
                    response = await client.get(
                        self.base_url,
                        headers=headers,
                        params={
                            "query": f"{keyword} {HOSPITAL_WORD}",
                            "x": lng,
                            "y": lat,
                            "radius": radius_m,
                            "size": 8,
                            "sort": "distance",
                        },
                    )
                    response.raise_for_status()
                    for document in response.json().get("documents", []):
                        hospitals.append(
                            {
                                "id": document["id"],
                                "name": document["place_name"],
                                "address": document.get("road_address_name")
                                or document.get("address_name", ""),
                                "phone": document.get("phone") or "Phone not available",
                                "lat": float(document["y"]),
                                "lng": float(document["x"]),
                                "distance": round(
                                    float(document.get("distance", 0)) / 1000,
                                    1,
                                ),
                                "department": department,
                                "opening_hours": "09:00 - 18:00",
                                "data_source": "kakao",
                            }
                        )
        except httpx.HTTPError:
            return self._fallback_hospitals(lat=lat, lng=lng, departments=departments)

        return self._deduplicate(hospitals) or self._fallback_hospitals(
            lat=lat,
            lng=lng,
            departments=departments,
        )

    def _deduplicate(self, hospitals: list[dict]) -> list[dict]:
        unique: dict[str, dict] = {}
        for hospital in hospitals:
            unique.setdefault(hospital["id"], hospital)
        return list(unique.values())

    def _fallback_hospitals(
        self,
        *,
        lat: float,
        lng: float,
        departments: list[str],
    ) -> list[dict]:
        templates = {
            DENTISTRY: [
                ("mock-dental-101", "\uc11c\uc6b8\uc5ec\ud589\uce58\uacfc\uc758\uc6d0", 0.0012, 0.0008),
                ("mock-dental-102", "\uba85\ub3d9\ubbf8\uc18c\uce58\uacfc\uc758\uc6d0", 0.0026, 0.0016),
            ],
            DERMATOLOGY: [
                ("mock-derma-101", "\uc885\ub85c\ud53c\ubd80\uacfc\uc758\uc6d0", 0.0018, -0.0011),
                ("mock-derma-102", "\uc11c\uc6b8\ub9d1\uc740\ud53c\ubd80\uacfc\uc758\uc6d0", 0.0031, 0.0014),
            ],
            INTERNAL_MEDICINE: [
                ("mock-internal-101", "\uba85\ub3d9\uae00\ub85c\ubc8c\uc758\uc6d0", 0.0014, 0.0012),
                ("mock-internal-102", "\uc2dc\uccad\ub0b4\uacfc\uc758\uc6d0", -0.0019, 0.0017),
            ],
            OPHTHALMOLOGY: [
                ("mock-eye-101", "\uc2dc\uccad\uc548\uacfc\uc758\uc6d0", 0.0010, -0.0016),
                ("mock-eye-102", "\uc11c\uc6b8\ubc1d\uc740\uc548\uacfc\uc758\uc6d0", 0.0025, 0.0021),
            ],
            ENT: [
                ("mock-ent-101", "\uc11c\uc6b8\uc774\ube44\uc778\ud6c4\uacfc\uc758\uc6d0", -0.0014, 0.0011),
                ("mock-ent-102", "\uc885\ub85c\uc774\ube44\uc778\ud6c4\uacfc\uc758\uc6d0", 0.0029, -0.0018),
            ],
            ORTHOPEDICS: [
                ("mock-ortho-101", "\uc2dc\uccad\uc815\ud615\uc678\uacfc\uc758\uc6d0", 0.0011, 0.0010),
                ("mock-ortho-102", "\uc885\ub85c\ud2bc\ud2bc\uc815\ud615\uc678\uacfc\uc758\uc6d0", 0.0022, -0.0015),
            ],
        }
        fallback: list[dict] = []
        for department in departments:
            for hospital_id, name, lat_offset, lng_offset in templates.get(
                department,
                templates[INTERNAL_MEDICINE],
            ):
                hospital_lat = lat + lat_offset
                hospital_lng = lng + lng_offset
                fallback.append(
                    {
                        "id": hospital_id,
                        "name": name,
                        "address": self._fallback_address(name),
                        "phone": "02-1234-5678",
                        "lat": hospital_lat,
                        "lng": hospital_lng,
                        "distance": round(
                            self._distance_km(lat, lng, hospital_lat, hospital_lng),
                            1,
                        ),
                        "department": department,
                        "opening_hours": "09:00 - 18:00",
                        "data_source": "fallback",
                    }
                )
        return fallback

    def _fallback_address(self, name: str) -> str:
        if "\uc885\ub85c" in name:
            return "\uc11c\uc6b8\ud2b9\ubcc4\uc2dc \uc885\ub85c\uad6c \uc885\ub85c 12"
        if "\uba85\ub3d9" in name:
            return "\uc11c\uc6b8\ud2b9\ubcc4\uc2dc \uc911\uad6c \uc744\uc9c0\ub85c 91"
        return "\uc11c\uc6b8\ud2b9\ubcc4\uc2dc \uc911\uad6c \uba85\ub3d9\uae38 24"

    def _distance_km(
        self,
        user_lat: float,
        user_lng: float,
        hospital_lat: float,
        hospital_lng: float,
    ) -> float:
        radius = 6371.0
        lat_delta = math.radians(hospital_lat - user_lat)
        lng_delta = math.radians(hospital_lng - user_lng)
        start_lat = math.radians(user_lat)
        end_lat = math.radians(hospital_lat)
        haversine = (
            math.sin(lat_delta / 2) ** 2
            + math.cos(start_lat) * math.cos(end_lat) * math.sin(lng_delta / 2) ** 2
        )
        return 2 * radius * math.asin(math.sqrt(haversine))
