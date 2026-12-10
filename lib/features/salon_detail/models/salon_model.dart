import '../../../base/base_data_model.dart';

class SalonModel extends BaseDataModel {
  const SalonModel({
    required this.id,
    required this.name,
    this.logo,
    this.cover,
    this.primaryColorHex,
    this.address = '',
    this.lat = 0.0,
    this.lng = 0.0,
    this.timings = '',
    this.serviceRadiusKm = 10.0,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.offersHomeService = true,
  });

  final String id;
  final String name;
  final String? logo;
  final String? cover;
  final String? primaryColorHex;
  final String address;
  final double lat;
  final double lng;
  final String timings;
  final double serviceRadiusKm;
  final double rating;
  final int reviewCount;
  final bool offersHomeService;

  factory SalonModel.fromJson(Map<String, dynamic> json) {
    return SalonModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      logo: json['logo']?.toString(),
      cover: json['cover']?.toString(),
      primaryColorHex: json['primaryColor']?.toString(),
      address: (json['address'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      timings: (json['timings'] ?? '').toString(),
      serviceRadiusKm: (json['serviceRadiusKm'] as num?)?.toDouble() ?? 10.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      offersHomeService: json['offersHomeService'] as bool? ?? true,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'cover': cover,
      'primaryColor': primaryColorHex,
      'address': address,
      'lat': lat,
      'lng': lng,
      'timings': timings,
      'serviceRadiusKm': serviceRadiusKm,
      'rating': rating,
      'reviewCount': reviewCount,
      'offersHomeService': offersHomeService,
    };
  }
}
