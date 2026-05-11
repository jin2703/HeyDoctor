from __future__ import annotations

from typing import Any
from xml.etree import ElementTree

import httpx

from app.core.config import settings
from app.services.departments import (
    DENTISTRY,
    DERMATOLOGY,
    ENT,
    INTERNAL_MEDICINE,
    OPHTHALMOLOGY,
    ORTHOPEDICS,
)


FeeItem = dict[str, Any]


class NonPaymentFeeService:
    def __init__(self) -> None:
        pass

    async def get_fee_items_for_hospital(
        self,
        *,
        hira_ykiho: str | None,
        department: str,
        symptoms: list[str],
    ) -> list[FeeItem]:
        if settings.hira_api_key and hira_ykiho:
            items = await self._fetch_hira_fee_items(hira_ykiho=hira_ykiho)
            ranked_items = self._rank_relevant_items(
                items=items,
                department=department,
                symptoms=symptoms,
            )
            if ranked_items:
                return ranked_items[:3]

        return self._guide_items(department=department, symptoms=symptoms)

    async def get_all_fee_items_for_hospital(
        self,
        *,
        hira_ykiho: str | None,
        department: str,
        symptoms: list[str],
    ) -> list[FeeItem]:
        if settings.hira_api_key and hira_ykiho:
            items = await self._fetch_hira_fee_items(
                hira_ykiho=hira_ykiho,
                fetch_all=True,
            )
            if items:
                return items

        return self._guide_items(department=department, symptoms=symptoms)

    async def _fetch_hira_fee_items(
        self,
        *,
        hira_ykiho: str,
        fetch_all: bool = False,
    ) -> list[FeeItem]:
        endpoint = (
            f"{settings.hira_non_payment_endpoint.rstrip('/')}"
            "/getNonPaymentItemHospDtlList"
        )
        timeout = httpx.Timeout(45.0, connect=10.0)
        num_rows = 100 if fetch_all else 50

        try:
            async with httpx.AsyncClient(timeout=timeout) as client:
                first_response = await client.get(
                    endpoint,
                    params={
                        "ServiceKey": settings.hira_api_key,
                        "pageNo": "1",
                        "numOfRows": str(num_rows),
                        "ykiho": hira_ykiho,
                    },
                )
                if first_response.status_code == 403:
                    return []
                first_response.raise_for_status()
                first_xml = first_response.content.decode("utf-8", errors="replace")
                items = self._parse_fee_items(first_xml)

                if not fetch_all:
                    return items

                total_count = self._parse_total_count(first_xml)
                if total_count <= num_rows:
                    return items

                page_count = (total_count + num_rows - 1) // num_rows
                for page_no in range(2, page_count + 1):
                    response = await client.get(
                        endpoint,
                        params={
                            "ServiceKey": settings.hira_api_key,
                            "pageNo": str(page_no),
                            "numOfRows": str(num_rows),
                            "ykiho": hira_ykiho,
                        },
                    )
                    if response.status_code == 403:
                        break
                    response.raise_for_status()
                    items.extend(
                        self._parse_fee_items(
                            response.content.decode("utf-8", errors="replace")
                        )
                    )
                return items
        except httpx.HTTPError:
            return []
        except ElementTree.ParseError:
            return []

    def _parse_fee_items(self, xml_text: str) -> list[FeeItem]:
        root = ElementTree.fromstring(xml_text)
        result_code = root.findtext("./header/resultCode")
        if result_code != "00":
            return []

        fee_items: list[FeeItem] = []
        for item in root.findall("./body/items/item"):
            name = self._first_text(
                item,
                "npayKorNm",
                "npayNm",
                "nprcItmNm",
                "itemNm",
            )
            current_price = self._first_int(item, "curAmt", "curAmtAvg", "price")
            min_price = self._first_int(item, "minAmt", "minPrc", "minPrice")
            max_price = self._first_int(item, "maxAmt", "maxPrc", "maxPrice")
            if not name or all(value is None for value in (current_price, min_price, max_price)):
                continue

            fee_items.append(
                {
                    "code": self._first_text(item, "npayCd", "nprcCd", "itemCd"),
                    "name": name,
                    "hospital_item_name": self._first_text(item, "yadmNpayCdNm"),
                    "current_price": current_price,
                    "min_price": min_price,
                    "max_price": max_price,
                    "price_label": self._format_price_label(
                        current_price=current_price,
                        min_price=min_price,
                        max_price=max_price,
                    ),
                    "source": "hira_non_payment",
                }
            )

        return fee_items

    def _parse_total_count(self, xml_text: str) -> int:
        root = ElementTree.fromstring(xml_text)
        value = root.findtext("./body/totalCount") or "0"
        try:
            return int(value)
        except ValueError:
            return 0

    def _rank_relevant_items(
        self,
        *,
        items: list[FeeItem],
        department: str,
        symptoms: list[str],
    ) -> list[FeeItem]:
        keywords = self._keywords_for(department=department, symptoms=symptoms)
        if not keywords:
            return items

        def score(item: FeeItem) -> int:
            searchable = f"{item.get('name', '')} {item.get('hospital_item_name', '')}"
            return sum(1 for keyword in keywords if keyword in searchable)

        matched = [item for item in items if score(item) > 0]
        return sorted(matched, key=score, reverse=True) if matched else items

    def _guide_items(self, *, department: str, symptoms: list[str]) -> list[FeeItem]:
        guides = _GUIDE_ITEMS.get(department, _GUIDE_ITEMS[INTERNAL_MEDICINE])
        symptom_guides: list[FeeItem] = []
        for symptom in symptoms:
            symptom_guides.extend(_SYMPTOM_GUIDE_ITEMS.get(symptom, []))

        combined = symptom_guides or guides
        return [self._build_guide_item(item) for item in combined[:3]]

    def _keywords_for(self, *, department: str, symptoms: list[str]) -> list[str]:
        keywords = list(_DEPARTMENT_KEYWORDS.get(department, []))
        for symptom in symptoms:
            keywords.extend(_SYMPTOM_KEYWORDS.get(symptom, []))
        return list(dict.fromkeys(keywords))

    def _build_guide_item(self, item: FeeItem) -> FeeItem:
        min_price = int(item["min_price"])
        max_price = int(item["max_price"])
        return {
            "code": str(item.get("code", "")),
            "name": str(item["name"]),
            "hospital_item_name": "",
            "current_price": None,
            "min_price": min_price,
            "max_price": max_price,
            "price_label": self._format_price_label(
                current_price=None,
                min_price=min_price,
                max_price=max_price,
            ),
            "source": "department_guide",
        }

    def _format_price_label(
        self,
        *,
        current_price: int | None,
        min_price: int | None,
        max_price: int | None,
    ) -> str:
        if current_price is not None:
            return f"{current_price:,} KRW"
        if min_price is not None and max_price is not None:
            return f"{min_price:,} - {max_price:,} KRW"
        if min_price is not None:
            return f"From {min_price:,} KRW"
        if max_price is not None:
            return f"Up to {max_price:,} KRW"
        return "Price unavailable"

    def _first_text(self, item: ElementTree.Element, *tags: str) -> str:
        for tag in tags:
            value = (item.findtext(tag) or "").strip()
            if value:
                return value
        return ""

    def _first_int(self, item: ElementTree.Element, *tags: str) -> int | None:
        for tag in tags:
            value = self._first_text(item, tag)
            if not value:
                continue
            digits = "".join(char for char in value if char.isdigit())
            if digits:
                return int(digits)
        return None


_SYMPTOM_KEYWORDS: dict[str, list[str]] = {
    "tooth_pain": ["\ubc1c\uce58", "\uce58\uc544", "\uce58\uacfc"],
    "skin_rash": ["\ud53c\ubd80", "\ub808\uc774\uc800", "\uc9c4\uc815"],
    "fever": ["\uac80\uc0ac", "\ub3c5\uac10", "\uc218\uc561"],
    "eye_pain": ["\uc548\uad6c", "\uc2dc\ub825", "\ucd08\uc74c\ud30c"],
    "ear_pain": ["\uccad\ub825", "\uc774\uba85", "\ub0b4\uc2dc\uacbd"],
    "sore_throat": ["\ub0b4\uc2dc\uacbd", "\uc774\ube44\uc778\ud6c4", "\uc74c\uc131"],
}

_DEPARTMENT_KEYWORDS: dict[str, list[str]] = {
    DENTISTRY: ["\uce58\uacfc", "\uce58\uc544", "\ubc1c\uce58"],
    DERMATOLOGY: ["\ud53c\ubd80", "\ub808\uc774\uc800", "\uc9c4\uc815"],
    INTERNAL_MEDICINE: ["\uac80\uc0ac", "\ucd08\uc74c\ud30c", "\uc218\uc561"],
    OPHTHALMOLOGY: ["\uc548\uad6c", "\uc2dc\ub825", "\ucd08\uc74c\ud30c"],
    ENT: ["\uccad\ub825", "\uc774\uba85", "\ub0b4\uc2dc\uacbd"],
    ORTHOPEDICS: ["\uc5d1\uc2a4\ub808\uc774", "\ubb3c\ub9ac\uce58\ub8cc", "\uc8fc\uc0ac"],
}

_SYMPTOM_GUIDE_ITEMS: dict[str, list[FeeItem]] = {
    "tooth_pain": [
        {"name": "\ub2e8\uc21c \ubc1c\uce58", "min_price": 10000, "max_price": 30000},
        {
            "name": "\ub9e4\ubcf5 \uc0ac\ub791\ub2c8 \ubc1c\uce58",
            "min_price": 50000,
            "max_price": 150000,
        },
    ],
    "skin_rash": [
        {"name": "\ud53c\ubd80 \uc9c4\uc815 \uce58\ub8cc", "min_price": 20000, "max_price": 60000},
        {"name": "\ud53c\ubd80 \ub808\uc774\uc800 \uce58\ub8cc", "min_price": 50000, "max_price": 200000},
    ],
    "fever": [
        {"name": "\ub3c5\uac10 \uac80\uc0ac", "min_price": 20000, "max_price": 40000},
        {"name": "\uc218\uc561 \ucc98\uce58", "min_price": 30000, "max_price": 80000},
    ],
    "eye_pain": [
        {"name": "\uc548\uad6c \ucd08\uc74c\ud30c", "min_price": 30000, "max_price": 90000},
        {"name": "\uc2dc\ub825\uad50\uc815 \uac80\uc0ac", "min_price": 50000, "max_price": 150000},
    ],
    "ear_pain": [
        {"name": "\uccad\ub825 \uac80\uc0ac", "min_price": 20000, "max_price": 70000},
        {"name": "\uc774\ube44\uc778\ud6c4 \ub0b4\uc2dc\uacbd", "min_price": 20000, "max_price": 60000},
    ],
    "sore_throat": [
        {"name": "\uc774\ube44\uc778\ud6c4 \ub0b4\uc2dc\uacbd", "min_price": 20000, "max_price": 60000},
        {"name": "\uc74c\uc131 \uac80\uc0ac", "min_price": 30000, "max_price": 80000},
    ],
    "ortho_sprain": [
        {"name": "\uc5d1\uc2a4\ub808\uc774 \uac80\uc0ac", "min_price": 10000, "max_price": 40000},
        {"name": "\ubb3c\ub9ac\uce58\ub8cc", "min_price": 10000, "max_price": 50000},
    ],
}

_GUIDE_ITEMS: dict[str, list[FeeItem]] = {
    DENTISTRY: _SYMPTOM_GUIDE_ITEMS["tooth_pain"],
    DERMATOLOGY: _SYMPTOM_GUIDE_ITEMS["skin_rash"],
    INTERNAL_MEDICINE: _SYMPTOM_GUIDE_ITEMS["fever"],
    OPHTHALMOLOGY: _SYMPTOM_GUIDE_ITEMS["eye_pain"],
    ENT: _SYMPTOM_GUIDE_ITEMS["ear_pain"],
    ORTHOPEDICS: _SYMPTOM_GUIDE_ITEMS["ortho_sprain"],
}
