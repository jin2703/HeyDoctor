class HospitalResult {
  const HospitalResult({
    required this.id,
    required this.name,
    required this.department,
    required this.distanceKm,
    required this.minPrice,
    required this.maxPrice,
    required this.priceSource,
    required this.dataSource,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.languages,
    required this.openingHours,
    this.priceRange,
  });

  final String id;
  final String name;
  final String department;
  final double distanceKm;
  final int minPrice;
  final int maxPrice;
  final String priceSource;
  final String dataSource;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final List<String> languages;
  final String openingHours;
  final String? priceRange;

  factory HospitalResult.fromJson(Map<String, dynamic> json) {
    return HospitalResult(
      id: json['id'].toString(),
      name: json['name'] as String,
      department: json['department'] as String,
      distanceKm: (json['distance'] as num).toDouble(),
      minPrice: json['min_price'] as int,
      maxPrice: json['max_price'] as int,
      priceSource: (json['price_source'] as String?) ?? 'department_average',
      dataSource: (json['data_source'] as String?) ?? 'fallback',
      address: json['address'] as String,
      phone: (json['phone'] as String?) ?? 'Phone not available',
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      languages: ((json['languages'] as List<dynamic>?) ?? const [])
          .map((item) => item.toString())
          .toList(),
      openingHours: (json['opening_hours'] as String?) ?? '09:00 - 18:00',
      priceRange: json['price_range'] as String?,
    );
  }

  String get formattedPrice =>
      '${_formatMoney(minPrice)} - ${_formatMoney(maxPrice)} KRW';

  String get priceSourceLabel {
    if (priceSource == 'matched_hira') {
      return 'HIRA fee match';
    }
    return 'Average fee guide';
  }

  String get dataSourceLabel {
    if (dataSource == 'merged') {
      return 'HIRA + Kakao';
    }
    if (dataSource == 'hira') {
      return 'HIRA profile';
    }
    if (dataSource == 'kakao') {
      return 'Kakao place';
    }
    return 'Sample profile';
  }

  static String _formatMoney(int amount) {
    final text = amount.toString();
    final buffer = StringBuffer();

    for (var index = 0; index < text.length; index++) {
      final reverseIndex = text.length - index;
      buffer.write(text[index]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}
