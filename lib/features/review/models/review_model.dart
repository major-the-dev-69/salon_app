import '../../../base/base_data_model.dart';

class ReviewModel extends BaseDataModel {
  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.stars,
    this.tags = const [],
    this.comment = '',
    this.serviceRating = 5,
    this.salonRating = 5,
  });

  final String id;
  final String bookingId;
  final int stars;
  final List<String> tags;
  final String comment;
  final int serviceRating;
  final int salonRating;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: (json['id'] ?? '').toString(),
      bookingId: (json['bookingId'] ?? '').toString(),
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      comment: (json['comment'] ?? '').toString(),
      serviceRating: (json['serviceRating'] as num?)?.toInt() ?? 5,
      salonRating: (json['salonRating'] as num?)?.toInt() ?? 5,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'stars': stars,
      'tags': tags,
      'comment': comment,
      'serviceRating': serviceRating,
      'salonRating': salonRating,
    };
  }
}
