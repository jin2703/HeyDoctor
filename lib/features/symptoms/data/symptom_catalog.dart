import 'package:flutter/material.dart';

import '../../../core/models/app_symptom.dart';

class AppDepartmentOption {
  const AppDepartmentOption({
    required this.code,
    required this.searchCode,
    required this.labels,
    required this.icon,
  });

  final String code;
  final String searchCode;
  final Map<String, String> labels;
  final IconData icon;

  String labelFor(String language) {
    return labels[language] ?? labels['en'] ?? code;
  }
}

const departmentOptions = <AppDepartmentOption>[
  AppDepartmentOption(
    code: 'dentistry',
    searchCode: 'department_dentistry',
    labels: {
      'en': 'Dentistry',
      'ko': '치과',
      'zh': '牙科',
      'ja': '歯科',
    },
    icon: Icons.medical_services_outlined,
  ),
  AppDepartmentOption(
    code: 'internal_medicine',
    searchCode: 'department_internal_medicine',
    labels: {
      'en': 'Internal medicine',
      'ko': '내과',
      'zh': '内科',
      'ja': '内科',
    },
    icon: Icons.monitor_heart_outlined,
  ),
  AppDepartmentOption(
    code: 'ophthalmology',
    searchCode: 'department_ophthalmology',
    labels: {
      'en': 'Ophthalmology',
      'ko': '안과',
      'zh': '眼科',
      'ja': '眼科',
    },
    icon: Icons.visibility_outlined,
  ),
  AppDepartmentOption(
    code: 'dermatology',
    searchCode: 'department_dermatology',
    labels: {
      'en': 'Dermatology',
      'ko': '피부과',
      'zh': '皮肤科',
      'ja': '皮膚科',
    },
    icon: Icons.healing_outlined,
  ),
  AppDepartmentOption(
    code: 'ent',
    searchCode: 'department_ent',
    labels: {
      'en': 'ENT',
      'ko': '이비인후과',
      'zh': '耳鼻喉科',
      'ja': '耳鼻咽喉科',
    },
    icon: Icons.hearing_outlined,
  ),
  AppDepartmentOption(
    code: 'orthopedics',
    searchCode: 'department_orthopedics',
    labels: {
      'en': 'Orthopedics',
      'ko': '정형외과',
      'zh': '骨科',
      'ja': '整形外科',
    },
    icon: Icons.accessibility_new_outlined,
  ),
];

const availableSymptoms = <AppSymptom>[
  ..._dentistrySymptoms,
  ..._internalMedicineSymptoms,
  ..._ophthalmologySymptoms,
  ..._dermatologySymptoms,
  ..._entSymptoms,
  ..._orthopedicsSymptoms,
];

List<AppSymptom> symptomsForDepartment(String departmentCode) {
  return availableSymptoms
      .where((symptom) => symptom.departmentCode == departmentCode)
      .toList(growable: false);
}

AppDepartmentOption departmentByCode(String departmentCode) {
  return departmentOptions.firstWhere(
    (department) => department.code == departmentCode,
    orElse: () => departmentOptions.first,
  );
}

const _dentistryLabels = {
  'en': 'Dentistry',
  'ko': '치과',
  'zh': '牙科',
  'ja': '歯科',
};

const _internalMedicineLabels = {
  'en': 'Internal medicine',
  'ko': '내과',
  'zh': '内科',
  'ja': '内科',
};

const _ophthalmologyLabels = {
  'en': 'Ophthalmology',
  'ko': '안과',
  'zh': '眼科',
  'ja': '眼科',
};

const _dermatologyLabels = {
  'en': 'Dermatology',
  'ko': '피부과',
  'zh': '皮肤科',
  'ja': '皮膚科',
};

const _entLabels = {
  'en': 'ENT',
  'ko': '이비인후과',
  'zh': '耳鼻喉科',
  'ja': '耳鼻咽喉科',
};

const _orthopedicsLabels = {
  'en': 'Orthopedics',
  'ko': '정형외과',
  'zh': '骨科',
  'ja': '整形外科',
};

const _dentistrySymptoms = <AppSymptom>[
  AppSymptom(
    code: 'dental_tooth_pain',
    departmentCode: 'dentistry',
    labels: {'en': 'Tooth pain', 'ko': '치통'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_gum_swelling',
    departmentCode: 'dentistry',
    labels: {'en': 'Swollen gums', 'ko': '잇몸 붓기'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_gum_bleeding',
    departmentCode: 'dentistry',
    labels: {'en': 'Bleeding gums', 'ko': '잇몸 출혈'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_cavity',
    departmentCode: 'dentistry',
    labels: {'en': 'Possible cavity', 'ko': '충치 의심'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_tooth_sensitivity',
    departmentCode: 'dentistry',
    labels: {'en': 'Tooth sensitivity', 'ko': '이 시림'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_wisdom_tooth_pain',
    departmentCode: 'dentistry',
    labels: {'en': 'Wisdom tooth pain', 'ko': '사랑니 통증'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_bad_breath',
    departmentCode: 'dentistry',
    labels: {'en': 'Bad breath', 'ko': '입 냄새'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_jaw_pain',
    departmentCode: 'dentistry',
    labels: {'en': 'Jaw pain', 'ko': '턱 통증'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_cracked_tooth',
    departmentCode: 'dentistry',
    labels: {'en': 'Cracked tooth', 'ko': '치아 깨짐'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
  AppSymptom(
    code: 'dental_mouth_ulcer',
    departmentCode: 'dentistry',
    labels: {'en': 'Mouth ulcer', 'ko': '구내염'},
    departments: _dentistryLabels,
    icon: Icons.medical_services_outlined,
  ),
];

const _internalMedicineSymptoms = <AppSymptom>[
  AppSymptom(
    code: 'internal_fever',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Fever', 'ko': '발열'},
    departments: _internalMedicineLabels,
    icon: Icons.thermostat_outlined,
  ),
  AppSymptom(
    code: 'internal_cough',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Cough', 'ko': '기침'},
    departments: _internalMedicineLabels,
    icon: Icons.masks_outlined,
  ),
  AppSymptom(
    code: 'internal_sputum',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Phlegm', 'ko': '가래'},
    departments: _internalMedicineLabels,
    icon: Icons.masks_outlined,
  ),
  AppSymptom(
    code: 'internal_abdominal_pain',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Abdominal pain', 'ko': '복통'},
    departments: _internalMedicineLabels,
    icon: Icons.local_dining_outlined,
  ),
  AppSymptom(
    code: 'internal_diarrhea',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Diarrhea', 'ko': '설사'},
    departments: _internalMedicineLabels,
    icon: Icons.local_dining_outlined,
  ),
  AppSymptom(
    code: 'internal_indigestion',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Indigestion', 'ko': '소화불량'},
    departments: _internalMedicineLabels,
    icon: Icons.local_dining_outlined,
  ),
  AppSymptom(
    code: 'internal_heartburn',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Heartburn', 'ko': '속쓰림'},
    departments: _internalMedicineLabels,
    icon: Icons.local_dining_outlined,
  ),
  AppSymptom(
    code: 'internal_headache',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Headache', 'ko': '두통'},
    departments: _internalMedicineLabels,
    icon: Icons.psychology_alt_outlined,
  ),
  AppSymptom(
    code: 'internal_dizziness',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Dizziness', 'ko': '어지러움'},
    departments: _internalMedicineLabels,
    icon: Icons.psychology_alt_outlined,
  ),
  AppSymptom(
    code: 'internal_body_aches',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Body aches', 'ko': '몸살'},
    departments: _internalMedicineLabels,
    icon: Icons.sick_outlined,
  ),
  AppSymptom(
    code: 'internal_fatigue',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Fatigue', 'ko': '피로감'},
    departments: _internalMedicineLabels,
    icon: Icons.battery_2_bar_outlined,
  ),
  AppSymptom(
    code: 'internal_vomiting',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Vomiting', 'ko': '구토'},
    departments: _internalMedicineLabels,
    icon: Icons.sick_outlined,
  ),
  AppSymptom(
    code: 'internal_blood_pressure',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Blood pressure issue', 'ko': '혈압 문제'},
    departments: _internalMedicineLabels,
    icon: Icons.monitor_heart_outlined,
  ),
  AppSymptom(
    code: 'internal_chest_tightness',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Chest tightness', 'ko': '가슴 답답함'},
    departments: _internalMedicineLabels,
    icon: Icons.monitor_heart_outlined,
  ),
  AppSymptom(
    code: 'internal_breathing_discomfort',
    departmentCode: 'internal_medicine',
    labels: {'en': 'Breathing discomfort', 'ko': '호흡 불편'},
    departments: _internalMedicineLabels,
    icon: Icons.air_outlined,
  ),
];

const _ophthalmologySymptoms = <AppSymptom>[
  AppSymptom(
    code: 'eye_redness',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Eye redness', 'ko': '눈 충혈'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_pain',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Eye pain', 'ko': '눈 통증'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_blurred_vision',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Blurred vision', 'ko': '시야 흐림'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_itching',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Itchy eyes', 'ko': '눈 가려움'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_watery',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Excessive tearing', 'ko': '눈물 과다'},
    departments: _ophthalmologyLabels,
    icon: Icons.water_drop_outlined,
  ),
  AppSymptom(
    code: 'eye_stye',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Stye', 'ko': '다래끼'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_vision_loss',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Vision loss', 'ko': '시력 저하'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_glare',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Glare halos', 'ko': '빛 번짐'},
    departments: _ophthalmologyLabels,
    icon: Icons.wb_sunny_outlined,
  ),
  AppSymptom(
    code: 'eye_dryness',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Dry eyes', 'ko': '안구 건조'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
  AppSymptom(
    code: 'eye_foreign_body',
    departmentCode: 'ophthalmology',
    labels: {'en': 'Foreign body feeling', 'ko': '눈 이물감'},
    departments: _ophthalmologyLabels,
    icon: Icons.visibility_outlined,
  ),
];

const _dermatologySymptoms = <AppSymptom>[
  AppSymptom(
    code: 'skin_itching',
    departmentCode: 'dermatology',
    labels: {'en': 'Itchy skin', 'ko': '피부 가려움'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_rash',
    departmentCode: 'dermatology',
    labels: {'en': 'Skin rash', 'ko': '피부 발진'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_acne',
    departmentCode: 'dermatology',
    labels: {'en': 'Acne', 'ko': '여드름'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_hives',
    departmentCode: 'dermatology',
    labels: {'en': 'Hives', 'ko': '두드러기'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_redness',
    departmentCode: 'dermatology',
    labels: {'en': 'Skin redness', 'ko': '피부 붉어짐'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_hair_loss',
    departmentCode: 'dermatology',
    labels: {'en': 'Hair loss', 'ko': '탈모'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_dryness',
    departmentCode: 'dermatology',
    labels: {'en': 'Dry skin', 'ko': '피부 건조'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_athletes_foot',
    departmentCode: 'dermatology',
    labels: {'en': 'Athlete’s foot', 'ko': '무좀'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_insect_bite',
    departmentCode: 'dermatology',
    labels: {'en': 'Insect bite', 'ko': '벌레 물림'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
  AppSymptom(
    code: 'skin_inflammation',
    departmentCode: 'dermatology',
    labels: {'en': 'Skin inflammation', 'ko': '피부 염증'},
    departments: _dermatologyLabels,
    icon: Icons.healing_outlined,
  ),
];

const _entSymptoms = <AppSymptom>[
  AppSymptom(
    code: 'ent_sore_throat',
    departmentCode: 'ent',
    labels: {'en': 'Sore throat', 'ko': '목 통증'},
    departments: _entLabels,
    icon: Icons.sick_outlined,
  ),
  AppSymptom(
    code: 'ent_runny_nose',
    departmentCode: 'ent',
    labels: {'en': 'Runny nose', 'ko': '콧물'},
    departments: _entLabels,
    icon: Icons.air_outlined,
  ),
  AppSymptom(
    code: 'ent_nasal_congestion',
    departmentCode: 'ent',
    labels: {'en': 'Nasal congestion', 'ko': '코막힘'},
    departments: _entLabels,
    icon: Icons.air_outlined,
  ),
  AppSymptom(
    code: 'ent_cough',
    departmentCode: 'ent',
    labels: {'en': 'Cough', 'ko': '기침'},
    departments: _entLabels,
    icon: Icons.masks_outlined,
  ),
  AppSymptom(
    code: 'ent_ear_pain',
    departmentCode: 'ent',
    labels: {'en': 'Ear pain', 'ko': '귀 통증'},
    departments: _entLabels,
    icon: Icons.hearing_outlined,
  ),
  AppSymptom(
    code: 'ent_tinnitus',
    departmentCode: 'ent',
    labels: {'en': 'Tinnitus', 'ko': '이명'},
    departments: _entLabels,
    icon: Icons.hearing_outlined,
  ),
  AppSymptom(
    code: 'ent_voice_change',
    departmentCode: 'ent',
    labels: {'en': 'Voice change', 'ko': '목소리 변화'},
    departments: _entLabels,
    icon: Icons.record_voice_over_outlined,
  ),
  AppSymptom(
    code: 'ent_tonsil_swelling',
    departmentCode: 'ent',
    labels: {'en': 'Swollen tonsils', 'ko': '편도 붓기'},
    departments: _entLabels,
    icon: Icons.sick_outlined,
  ),
  AppSymptom(
    code: 'ent_rhinitis',
    departmentCode: 'ent',
    labels: {'en': 'Rhinitis symptoms', 'ko': '비염 증상'},
    departments: _entLabels,
    icon: Icons.air_outlined,
  ),
  AppSymptom(
    code: 'ent_dizziness',
    departmentCode: 'ent',
    labels: {'en': 'Dizziness', 'ko': '어지러움'},
    departments: _entLabels,
    icon: Icons.hearing_outlined,
  ),
];

const _orthopedicsSymptoms = <AppSymptom>[
  AppSymptom(
    code: 'ortho_back_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Back pain', 'ko': '허리 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_neck_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Neck pain', 'ko': '목 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_knee_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Knee pain', 'ko': '무릎 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_shoulder_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Shoulder pain', 'ko': '어깨 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_wrist_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Wrist pain', 'ko': '손목 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_ankle_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Ankle pain', 'ko': '발목 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_joint_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Joint pain', 'ko': '관절 통증'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_muscle_pain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Muscle pain', 'ko': '근육통'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_fracture_suspected',
    departmentCode: 'orthopedics',
    labels: {'en': 'Possible fracture', 'ko': '골절 의심'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_sprain',
    departmentCode: 'orthopedics',
    labels: {'en': 'Sprain', 'ko': '삠/염좌'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_disc_suspected',
    departmentCode: 'orthopedics',
    labels: {'en': 'Possible disc issue', 'ko': '디스크 의심'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
  AppSymptom(
    code: 'ortho_sports_injury',
    departmentCode: 'orthopedics',
    labels: {'en': 'Sports injury', 'ko': '운동 부상'},
    departments: _orthopedicsLabels,
    icon: Icons.accessibility_new_outlined,
  ),
];
