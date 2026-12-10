import '../../../base/base_data_model.dart';

class WorkerModel extends BaseDataModel {
  const WorkerModel({
    required this.id,
    required this.name,
    this.photo,
    this.skills = const [],
    this.rating = 0.0,
    this.isVerified = false,
    this.isOnline = false,
    this.lat,
    this.lng,
  });

  final String id;
  final String name;
  final String? photo;
  final List<String> skills;
  final double rating;
  final bool isVerified;
  final bool isOnline;
  final double? lat;
  final double? lng;

  factory WorkerModel.fromJson(Map<String, dynamic> json) {
    final loc = json['lastLocation'] as Map<String, dynamic>?;
    return WorkerModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      photo: json['photo']?.toString(),
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      isVerified: json['isVerified'] as bool? ?? false,
      isOnline: json['isOnline'] as bool? ?? false,
      lat: (loc?['lat'] as num?)?.toDouble(),
      lng: (loc?['lng'] as num?)?.toDouble(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'photo': photo,
      'skills': skills,
      'rating': rating,
      'isVerified': isVerified,
      'isOnline': isOnline,
      if (lat != null && lng != null)
        'lastLocation': {'lat': lat, 'lng': lng},
    };
  }
}
