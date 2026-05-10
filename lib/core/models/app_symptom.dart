import 'package:flutter/material.dart';

class AppSymptom {
  const AppSymptom({
    required this.code,
    required this.label,
    required this.department,
    required this.icon,
    required this.koreanLabel,
    required this.koreanDepartment,
    this.isEmergency = false,
  });

  final String code;
  final String label;
  final String department;
  final IconData icon;
  final String koreanLabel;
  final String koreanDepartment;
  final bool isEmergency;

  String labelFor(String language) {
    if (language == 'ko') {
      return koreanLabel;
    }
    return label;
  }

  String departmentFor(String language) {
    if (language == 'ko') {
      return koreanDepartment;
    }
    return department;
  }
}
