import '../../../base/base_data_model.dart';
import '../../services/models/service_model.dart';

class ServiceStepModel extends BaseDataModel {
  const ServiceStepModel({
    required this.title,
    required this.description,
    required this.durationMin,
  });

  final String title;
  final String description;
  final int durationMin;

  factory ServiceStepModel.fromJson(Map<String, dynamic> json) {
    return ServiceStepModel(
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      durationMin: (json['durationMin'] as num?)?.toInt() ?? 10,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'durationMin': durationMin,
    };
  }
}

class ServiceProductModel extends BaseDataModel {
  const ServiceProductModel({
    required this.brand,
    required this.name,
    required this.benefit,
    required this.imageUrl,
  });

  final String brand;
  final String name;
  final String benefit;
  final String imageUrl;

  factory ServiceProductModel.fromJson(Map<String, dynamic> json) {
    return ServiceProductModel(
      brand: (json['brand'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      benefit: (json['benefit'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'name': name,
      'benefit': benefit,
      'imageUrl': imageUrl,
    };
  }
}

class BeforeAfterModel extends BaseDataModel {
  const BeforeAfterModel({
    required this.title,
    required this.beforeImage,
    required this.afterImage,
  });

  final String title;
  final String beforeImage;
  final String afterImage;

  factory BeforeAfterModel.fromJson(Map<String, dynamic> json) {
    return BeforeAfterModel(
      title: (json['title'] ?? '').toString(),
      beforeImage: (json['beforeImage'] ?? '').toString(),
      afterImage: (json['afterImage'] ?? '').toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'beforeImage': beforeImage,
      'afterImage': afterImage,
    };
  }
}

class ServiceReviewItem extends BaseDataModel {
  const ServiceReviewItem({
    required this.id,
    required this.authorName,
    required this.avatarUrl,
    required this.rating,
    required this.dateLabel,
    required this.comment,
    this.tags = const [],
    this.isVerified = true,
  });

  final String id;
  final String authorName;
  final String avatarUrl;
  final int rating;
  final String dateLabel;
  final String comment;
  final List<String> tags;
  final bool isVerified;

  factory ServiceReviewItem.fromJson(Map<String, dynamic> json) {
    return ServiceReviewItem(
      id: (json['id'] ?? '').toString(),
      authorName: (json['authorName'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      dateLabel: (json['dateLabel'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isVerified: json['isVerified'] as bool? ?? true,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'dateLabel': dateLabel,
      'comment': comment,
      'tags': tags,
      'isVerified': isVerified,
    };
  }
}

class ServiceDetailModel extends BaseDataModel {
  const ServiceDetailModel({
    required this.service,
    this.subtitle = '',
    this.gallery = const [],
    this.rating = 4.8,
    this.reviewCount = 0,
    this.bookedCountLabel = '',
    this.originalPrice,
    this.originalHomePrice,
    this.discountLabel,
    this.highlights = const [],
    this.longDescription = '',
    this.inclusions = const [],
    this.productsUsed = const [],
    this.beforeAfter = const [],
    this.hygieneNotes = const [],
    this.reviews = const [],
    this.ratingBreakdown = const {5: 0.78, 4: 0.14, 3: 0.05, 2: 0.02, 1: 0.01},
  });

  final ServiceModel service;
  final String subtitle;
  final List<String> gallery;
  final double rating;
  final int reviewCount;
  final String bookedCountLabel;
  final double? originalPrice;
  final double? originalHomePrice;
  final String? discountLabel;
  final List<String> highlights;
  final String longDescription;
  final List<ServiceStepModel> inclusions;
  final List<ServiceProductModel> productsUsed;
  final List<BeforeAfterModel> beforeAfter;
  final List<String> hygieneNotes;
  final List<ServiceReviewItem> reviews;
  final Map<int, double> ratingBreakdown;

  factory ServiceDetailModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['ratingBreakdown'] as Map<String, dynamic>?;
    final parsedBreakdown = <int, double>{};
    if (rawBreakdown != null) {
      rawBreakdown.forEach((k, v) {
        final key = int.tryParse(k);
        if (key != null && v is num) {
          parsedBreakdown[key] = v.toDouble();
        }
      });
    }

    return ServiceDetailModel(
      service: ServiceModel.fromJson(
        Map<String, dynamic>.from(json['service'] as Map? ?? const {}),
      ),
      subtitle: (json['subtitle'] ?? '').toString(),
      gallery: (json['gallery'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      bookedCountLabel: (json['bookedCountLabel'] ?? '').toString(),
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      originalHomePrice: (json['originalHomePrice'] as num?)?.toDouble(),
      discountLabel: json['discountLabel']?.toString(),
      highlights: (json['highlights'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      longDescription: (json['longDescription'] ?? '').toString(),
      inclusions: (json['inclusions'] as List<dynamic>?)
              ?.map((e) =>
                  ServiceStepModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      productsUsed: (json['productsUsed'] as List<dynamic>?)
              ?.map((e) =>
                  ServiceProductModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      beforeAfter: (json['beforeAfter'] as List<dynamic>?)
              ?.map((e) =>
                  BeforeAfterModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      hygieneNotes: (json['hygieneNotes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) =>
                  ServiceReviewItem.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      ratingBreakdown: parsedBreakdown.isNotEmpty
          ? parsedBreakdown
          : const {5: 0.78, 4: 0.14, 3: 0.05, 2: 0.02, 1: 0.01},
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'service': service.toJson(),
      'subtitle': subtitle,
      'gallery': gallery,
      'rating': rating,
      'reviewCount': reviewCount,
      'bookedCountLabel': bookedCountLabel,
      'originalPrice': originalPrice,
      'originalHomePrice': originalHomePrice,
      'discountLabel': discountLabel,
      'highlights': highlights,
      'longDescription': longDescription,
      'inclusions': inclusions.map((e) => e.toJson()).toList(),
      'productsUsed': productsUsed.map((e) => e.toJson()).toList(),
      'beforeAfter': beforeAfter.map((e) => e.toJson()).toList(),
      'hygieneNotes': hygieneNotes,
      'reviews': reviews.map((e) => e.toJson()).toList(),
      'ratingBreakdown':
          ratingBreakdown.map((k, v) => MapEntry(k.toString(), v)),
    };
  }
}
