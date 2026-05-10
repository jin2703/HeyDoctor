import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/hospital_result.dart';

class HospitalApiClient {
  HospitalApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  Future<List<HospitalResult>> fetchHospitals({
    required double lat,
    required double lng,
    required List<String> symptoms,
    required String sort,
  }) async {
    final uri = Uri.parse('$baseUrl/hospitals').replace(
      queryParameters: <String, dynamic>{
        'lat': lat.toString(),
        'lng': lng.toString(),
        'sort': sort,
        'radius_km': '3',
        'symptoms': symptoms,
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw HospitalApiException(
        'Backend request failed with status ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => HospitalResult.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<HospitalResult> fetchHospitalDetail(String hospitalId) async {
    final uri = Uri.parse('$baseUrl/hospital/$hospitalId');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw HospitalApiException(
        'Hospital detail failed with status ${response.statusCode}.',
      );
    }
    return HospitalResult.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}

class HospitalApiException implements Exception {
  const HospitalApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
