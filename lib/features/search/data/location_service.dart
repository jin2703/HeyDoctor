import 'dart:async';

import 'package:flutter/services.dart';

class AppLocation {
  const AppLocation({
    required this.lat,
    required this.lng,
    required this.isFallback,
  });

  final double lat;
  final double lng;
  final bool isFallback;

  String get label {
    if (isFallback) {
      return 'Temporary location: Dongseo University, Busan';
    }
    return 'Using current GPS location';
  }
}

class LocationService {
  static const _channel = MethodChannel('hey_doctor/location');
  static const _useTemporaryDongseoLocation = true;

  static const _demoLocation = AppLocation(
    lat: 35.146464842857,
    lng: 129.01133759051,
    isFallback: true,
  );

  Future<AppLocation> resolveCurrentLocation() async {
    if (_useTemporaryDongseoLocation) {
      return _demoLocation;
    }

    try {
      final payload = await _channel
          .invokeMapMethod<String, dynamic>('getCurrentLocation')
          .timeout(const Duration(seconds: 4));
      final lat = (payload?['lat'] as num?)?.toDouble();
      final lng = (payload?['lng'] as num?)?.toDouble();

      if (lat == null || lng == null) {
        return _demoLocation;
      }

      return AppLocation(lat: lat, lng: lng, isFallback: false);
    } on TimeoutException {
      return _demoLocation;
    } on PlatformException {
      return _demoLocation;
    } on MissingPluginException {
      return _demoLocation;
    }
  }
}
