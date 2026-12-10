import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';

class UserModel extends BaseDataModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.gender = Gender.unisex,
    this.photo,
    this.role = UserRole.customer,
    this.salonId,
  });

  final String id;
  final String name;
  final String phone;
  final Gender gender;
  final String? photo;
  final UserRole role;
  final String? salonId;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      gender: Gender.fromString(json['gender']?.toString()),
      photo: json['photo']?.toString(),
      role: UserRole.fromString(json['role']?.toString()),
      salonId: json['salonId']?.toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'gender': gender.name,
      'photo': photo,
      'role': role.name,
      'salonId': salonId,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    Gender? gender,
    String? photo,
    UserRole? role,
    String? salonId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      photo: photo ?? this.photo,
      role: role ?? this.role,
      salonId: salonId ?? this.salonId,
    );
  }
}
