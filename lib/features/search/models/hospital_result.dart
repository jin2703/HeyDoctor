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
    this.feeItems = const [],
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
  final List<TreatmentFeeItem> feeItems;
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
      feeItems: ((json['fee_items'] as List<dynamic>?) ?? const [])
          .map((item) => TreatmentFeeItem.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(),
      priceRange: json['price_range'] as String?,
    );
  }

  String get formattedPrice =>
      '${_formatMoneyAmount(minPrice)} - ${_formatMoneyAmount(maxPrice)} KRW';

  String get priceSourceLabel {
    if (priceSource == 'matched_hira') {
      return 'HIRA fee match';
    }
    if (priceSource == 'hira_non_payment') {
      return 'HIRA non-covered fee';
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

  String get feePreviewLabel {
    if (feeItems.isEmpty) {
      return '';
    }
    final first = feeItems.first;
    if (feeItems.length == 1) {
      return '${first.name}: ${first.formattedPrice}';
    }
    return '${first.name}: ${first.formattedPrice} +${feeItems.length - 1}';
  }
}

class TreatmentFeeItem {
  const TreatmentFeeItem({
    required this.code,
    required this.name,
    required this.hospitalItemName,
    required this.currentPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.priceLabel,
    required this.source,
  });

  final String code;
  final String name;
  final String hospitalItemName;
  final int? currentPrice;
  final int? minPrice;
  final int? maxPrice;
  final String priceLabel;
  final String source;

  factory TreatmentFeeItem.fromJson(Map<String, dynamic> json) {
    return TreatmentFeeItem(
      code: (json['code'] as String?) ?? '',
      name: json['name'] as String,
      hospitalItemName: (json['hospital_item_name'] as String?) ?? '',
      currentPrice: _readInt(json['current_price']),
      minPrice: _readInt(json['min_price']),
      maxPrice: _readInt(json['max_price']),
      priceLabel: (json['price_label'] as String?) ?? '',
      source: (json['source'] as String?) ?? 'department_guide',
    );
  }

  String get formattedPrice {
    if (priceLabel.isNotEmpty) {
      return priceLabel;
    }
    if (currentPrice != null) {
      return '${_formatMoneyAmount(currentPrice!)} KRW';
    }
    if (minPrice != null && maxPrice != null) {
      return '${_formatMoneyAmount(minPrice!)} - ${_formatMoneyAmount(maxPrice!)} KRW';
    }
    return 'Price unavailable';
  }

  String get sourceLabel {
    if (source == 'hira_non_payment') {
      return 'HIRA non-covered fee';
    }
    return 'Fee guide';
  }

  static int? _readInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value.toString());
  }
}

String _formatMoneyAmount(int amount) {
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
