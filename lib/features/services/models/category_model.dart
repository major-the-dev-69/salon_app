import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';

class CategoryModel extends BaseDataModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.gender = Gender.unisex,
    this.order = 0,
  });

  final String id;
  final String name;
  final String? icon;
  final Gender gender;
  final int order;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      icon: json['icon']?.toString(),
      gender: Gender.fromString(json['gender']?.toString()),
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'gender': gender.name,
      'order': order,
    };
  }
}
