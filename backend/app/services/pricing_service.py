from app.services.departments import (
    DENTISTRY,
    DERMATOLOGY,
    ENT,
    FAMILY_MEDICINE,
    INTERNAL_MEDICINE,
    OPHTHALMOLOGY,
    ORTHOPEDICS,
)


DEPARTMENT_PRICE_TABLE: dict[str, tuple[int, int]] = {
    DENTISTRY: (10000, 30000),
    DERMATOLOGY: (15000, 40000),
    INTERNAL_MEDICINE: (10000, 25000),
    OPHTHALMOLOGY: (10000, 35000),
    ENT: (10000, 25000),
    ORTHOPEDICS: (15000, 40000),
    FAMILY_MEDICINE: (10000, 25000),
}


def get_department_price_range(department: str) -> tuple[int, int]:
    return DEPARTMENT_PRICE_TABLE.get(department, (15000, 35000))
