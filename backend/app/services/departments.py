from __future__ import annotations


DENTISTRY = "\uce58\uacfc"
DERMATOLOGY = "\ud53c\ubd80\uacfc"
INTERNAL_MEDICINE = "\ub0b4\uacfc"
OPHTHALMOLOGY = "\uc548\uacfc"
ENT = "\uc774\ube44\uc778\ud6c4\uacfc"
ORTHOPEDICS = "\uc815\ud615\uc678\uacfc"
FAMILY_MEDICINE = "\uac00\uc815\uc758\ud559\uacfc"

SYMPTOM_TO_DEPARTMENT: dict[str, str] = {
    "tooth_pain": DENTISTRY,
    "skin_rash": DERMATOLOGY,
    "fever": INTERNAL_MEDICINE,
    "eye_pain": OPHTHALMOLOGY,
    "ear_pain": ENT,
    "sore_throat": ENT,
    "stomachache": INTERNAL_MEDICINE,
    "headache": INTERNAL_MEDICINE,
    "cough": INTERNAL_MEDICINE,
    "sprain": ORTHOPEDICS,
}

DEPARTMENT_KEYWORDS: dict[str, list[str]] = {
    DENTISTRY: [DENTISTRY, "\uce58\uacfc\uc758\uc6d0"],
    DERMATOLOGY: [DERMATOLOGY, "\ud53c\ubd80\uacfc\uc758\uc6d0"],
    INTERNAL_MEDICINE: [INTERNAL_MEDICINE, "\ub0b4\uacfc\uc758\uc6d0"],
    OPHTHALMOLOGY: [OPHTHALMOLOGY, "\uc548\uacfc\uc758\uc6d0"],
    ENT: [ENT, "\uc774\ube44\uc778\ud6c4\uacfc\uc758\uc6d0"],
    ORTHOPEDICS: [ORTHOPEDICS, "\uc815\ud615\uc678\uacfc\uc758\uc6d0"],
    FAMILY_MEDICINE: [FAMILY_MEDICINE, "\uac00\uc815\uc758\ud559\uacfc"],
}

DEPARTMENT_ENGLISH_LABELS: dict[str, str] = {
    DENTISTRY: "Dentistry",
    DERMATOLOGY: "Dermatology",
    INTERNAL_MEDICINE: "Internal medicine",
    OPHTHALMOLOGY: "Ophthalmology",
    ENT: "ENT",
    ORTHOPEDICS: "Orthopedics",
    FAMILY_MEDICINE: "Family medicine",
}

DEPARTMENT_HIRA_CODES: dict[str, str] = {
    INTERNAL_MEDICINE: "01",
    ORTHOPEDICS: "05",
    OPHTHALMOLOGY: "12",
    ENT: "13",
    DERMATOLOGY: "14",
    DENTISTRY: "49",
}


def departments_for_symptoms(symptoms: list[str]) -> list[str]:
    departments: list[str] = []
    for symptom in symptoms[:3]:
        department = SYMPTOM_TO_DEPARTMENT.get(symptom)
        if department and department not in departments:
            departments.append(department)
    return departments or [INTERNAL_MEDICINE]
