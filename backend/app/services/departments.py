from __future__ import annotations


DENTISTRY = "\uce58\uacfc"
DERMATOLOGY = "\ud53c\ubd80\uacfc"
INTERNAL_MEDICINE = "\ub0b4\uacfc"
OPHTHALMOLOGY = "\uc548\uacfc"
ENT = "\uc774\ube44\uc778\ud6c4\uacfc"
ORTHOPEDICS = "\uc815\ud615\uc678\uacfc"
FAMILY_MEDICINE = "\uac00\uc815\uc758\ud559\uacfc"

_DENTAL_SYMPTOMS = (
    "tooth_pain",
    "dental_tooth_pain",
    "dental_gum_swelling",
    "dental_gum_bleeding",
    "dental_cavity",
    "dental_tooth_sensitivity",
    "dental_wisdom_tooth_pain",
    "dental_bad_breath",
    "dental_jaw_pain",
    "dental_cracked_tooth",
    "dental_mouth_ulcer",
)

_INTERNAL_MEDICINE_SYMPTOMS = (
    "fever",
    "stomachache",
    "headache",
    "cough",
    "internal_fever",
    "internal_cough",
    "internal_sputum",
    "internal_abdominal_pain",
    "internal_diarrhea",
    "internal_indigestion",
    "internal_heartburn",
    "internal_headache",
    "internal_dizziness",
    "internal_body_aches",
    "internal_fatigue",
    "internal_vomiting",
    "internal_blood_pressure",
    "internal_chest_tightness",
    "internal_breathing_discomfort",
)

_OPHTHALMOLOGY_SYMPTOMS = (
    "eye_pain",
    "eye_redness",
    "eye_blurred_vision",
    "eye_itching",
    "eye_watery",
    "eye_stye",
    "eye_vision_loss",
    "eye_glare",
    "eye_dryness",
    "eye_foreign_body",
)

_DERMATOLOGY_SYMPTOMS = (
    "skin_rash",
    "skin_itching",
    "skin_acne",
    "skin_hives",
    "skin_redness",
    "skin_hair_loss",
    "skin_dryness",
    "skin_athletes_foot",
    "skin_insect_bite",
    "skin_inflammation",
)

_ENT_SYMPTOMS = (
    "ear_pain",
    "sore_throat",
    "ent_sore_throat",
    "ent_runny_nose",
    "ent_nasal_congestion",
    "ent_cough",
    "ent_ear_pain",
    "ent_tinnitus",
    "ent_voice_change",
    "ent_tonsil_swelling",
    "ent_rhinitis",
    "ent_dizziness",
)

_ORTHOPEDICS_SYMPTOMS = (
    "sprain",
    "ortho_back_pain",
    "ortho_neck_pain",
    "ortho_knee_pain",
    "ortho_shoulder_pain",
    "ortho_wrist_pain",
    "ortho_ankle_pain",
    "ortho_joint_pain",
    "ortho_muscle_pain",
    "ortho_fracture_suspected",
    "ortho_sprain",
    "ortho_disc_suspected",
    "ortho_sports_injury",
)

SYMPTOM_TO_DEPARTMENT: dict[str, str] = {
    "department_dentistry": DENTISTRY,
    "department_internal_medicine": INTERNAL_MEDICINE,
    "department_ophthalmology": OPHTHALMOLOGY,
    "department_dermatology": DERMATOLOGY,
    "department_ent": ENT,
    "department_orthopedics": ORTHOPEDICS,
    **{symptom: DENTISTRY for symptom in _DENTAL_SYMPTOMS},
    **{symptom: INTERNAL_MEDICINE for symptom in _INTERNAL_MEDICINE_SYMPTOMS},
    **{symptom: OPHTHALMOLOGY for symptom in _OPHTHALMOLOGY_SYMPTOMS},
    **{symptom: DERMATOLOGY for symptom in _DERMATOLOGY_SYMPTOMS},
    **{symptom: ENT for symptom in _ENT_SYMPTOMS},
    **{symptom: ORTHOPEDICS for symptom in _ORTHOPEDICS_SYMPTOMS},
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
