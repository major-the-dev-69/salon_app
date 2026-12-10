import '../../../base/base_data_model.dart';

class AddressModel extends BaseDataModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.line1,
    this.landmark = '',
    this.lat = 0.0,
    this.lng = 0.0,
  });

  final String id;
  final String label;
  final String line1;
  final String landmark;
  final double lat;
  final double lng;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? 'Home').toString(),
      line1: (json['line1'] ?? '').toString(),
      landmark: (json['landmark'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'line1': line1,
      'landmark': landmark,
      'lat': lat,
      'lng': lng,
    };
  }
}
