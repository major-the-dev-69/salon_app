import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';

class ServiceModel extends BaseDataModel {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.categoryId,
    this.salonId = '',
    this.gender = Gender.unisex,
    this.availability = ServiceAvailability.both,
    required this.price,
    this.homePrice,
    this.durationMin = 30,
    this.images = const [],
    this.description = '',
    this.isActive = true,
    this.eligibleWorkerIds = const [],
  });

  final String id;
  final String name;
  final String categoryId;
  final String salonId;
  final Gender gender;
  final ServiceAvailability availability;
  final double price;
  final double? homePrice;
  final int durationMin;
  final List<String> images;
  final String description;
  final bool isActive;
  final List<String> eligibleWorkerIds;

  double effectivePrice(OrderType orderType) {
    if (orderType == OrderType.home && homePrice != null) {
      return homePrice!;
    }
    return price;
  }

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? '').toString(),
      salonId: (json['salonId'] ?? '').toString(),
      gender: Gender.fromString(json['gender']?.toString()),
      availability:
          ServiceAvailability.fromString(json['availability']?.toString()),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      homePrice: (json['homePrice'] as num?)?.toDouble(),
      durationMin: (json['durationMin'] as num?)?.toInt() ?? 30,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      description: (json['description'] ?? '').toString(),
      isActive: json['isActive'] as bool? ?? true,
      eligibleWorkerIds: (json['eligibleWorkerIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'salonId': salonId,
      'gender': gender.name,
      'availability': availability.name,
      'price': price,
      'homePrice': homePrice,
      'durationMin': durationMin,
      'images': images,
      'description': description,
      'isActive': isActive,
      'eligibleWorkerIds': eligibleWorkerIds,
    };
  }
}
