import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';

class QrTokenModel extends BaseDataModel {
  const QrTokenModel({
    required this.token,
    required this.type,
    required this.expiresAt,
    required this.otp,
  });

  final String token;
  final QrType type;
  final DateTime expiresAt;
  final String otp;

  factory QrTokenModel.fromJson(Map<String, dynamic> json) {
    return QrTokenModel(
      token: (json['token'] ?? '').toString(),
      type: QrType.fromString(json['type']?.toString()),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
          DateTime.now().add(const Duration(minutes: 3)),
      otp: (json['otp'] ?? '').toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'type': type.name,
      'expiresAt': expiresAt.toIso8601String(),
      'otp': otp,
    };
  }
}
