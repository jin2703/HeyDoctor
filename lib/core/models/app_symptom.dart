import 'package:flutter/material.dart';

class AppSymptom {
  const AppSymptom({
    required this.code,
    required this.departmentCode,
    required this.labels,
    required this.departments,
    required this.icon,
    this.isEmergency = false,
  });

  final String code;
  final String departmentCode;
  final Map<String, String> labels;
  final Map<String, String> departments;
  final IconData icon;
  final bool isEmergency;

  String get label => labels['en'] ?? code;

  String get department => departments['en'] ?? '';

  String labelFor(String language) {
    return labels[language] ?? labels['en'] ?? code;
  }

  String departmentFor(String language) {
    return departments[language] ?? departments['en'] ?? '';
  }
}
