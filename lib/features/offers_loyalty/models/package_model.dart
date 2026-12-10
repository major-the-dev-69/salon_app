import '../../../base/base_data_model.dart';

class PackageModel extends BaseDataModel {
  const PackageModel({
    required this.id,
    required this.name,
    this.serviceIds = const [],
    required this.price,
    this.validity = '',
    this.description = '',
  });

  final String id;
  final String name;
  final List<String> serviceIds;
  final double price;
  final String validity;
  final String description;

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      serviceIds: (json['serviceIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      validity: (json['validity'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'serviceIds': serviceIds,
      'price': price,
      'validity': validity,
      'description': description,
    };
  }
}

class OfferModel extends BaseDataModel {
  const OfferModel({
    required this.id,
    required this.code,
    required this.title,
    this.description = '',
    this.discountPercent = 0,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final int discountPercent;

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'discountPercent': discountPercent,
    };
  }
}
