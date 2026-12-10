import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';

class HairstyleModel extends BaseDataModel {
  const HairstyleModel({
    required this.id,
    required this.title,
    this.images = const [],
    this.tags = const [],
    this.gender = Gender.unisex,
    this.length = 'Medium',
    this.hairType = 'All',
    this.linkedServiceId,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final List<String> images;
  final List<String> tags;
  final Gender gender;
  final String length;
  final String hairType;
  final String? linkedServiceId;
  final bool isFeatured;

  factory HairstyleModel.fromJson(Map<String, dynamic> json) {
    return HairstyleModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      gender: Gender.fromString(json['gender']?.toString()),
      length: (json['length'] ?? 'Medium').toString(),
      hairType: (json['hairType'] ?? 'All').toString(),
      linkedServiceId: json['linkedServiceId']?.toString(),
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'images': images,
      'tags': tags,
      'gender': gender.name,
      'length': length,
      'hairType': hairType,
      'linkedServiceId': linkedServiceId,
      'isFeatured': isFeatured,
    };
  }
}
