import '../../../base/base_data_model.dart';
import '../../../core/config/app_enums.dart';
import '../../address/models/address_model.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';

class BookingModel extends BaseDataModel {
  const BookingModel({
    required this.id,
    required this.salonId,
    this.salonName = '',
    this.worker,
    this.orderType = OrderType.salon,
    this.services = const [],
    this.address,
    required this.slotStart,
    this.status = BookingStatus.requested,
    this.paymentMode = PaymentMode.cash,
    this.paymentStatus = PaymentStatus.pending,
    this.totalAmount = 0.0,
    this.startedAt,
    this.endedAt,
  });

  final String id;
  final String salonId;
  final String salonName;
  final WorkerModel? worker;
  final OrderType orderType;
  final List<ServiceModel> services;
  final AddressModel? address;
  final DateTime slotStart;
  final BookingStatus status;
  final PaymentMode paymentMode;
  final PaymentStatus paymentStatus;
  final double totalAmount;
  final DateTime? startedAt;
  final DateTime? endedAt;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: (json['id'] ?? '').toString(),
      salonId: (json['salonId'] ?? '').toString(),
      salonName: (json['salonName'] ?? '').toString(),
      worker: json['worker'] is Map<String, dynamic>
          ? WorkerModel.fromJson(Map<String, dynamic>.from(json['worker']))
          : null,
      orderType: OrderType.fromString(json['orderType']?.toString()),
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      address: json['address'] is Map<String, dynamic>
          ? AddressModel.fromJson(Map<String, dynamic>.from(json['address']))
          : null,
      slotStart: DateTime.tryParse(json['slotStart']?.toString() ?? '') ??
          DateTime.now(),
      status: BookingStatus.fromString(json['status']?.toString()),
      paymentMode: PaymentMode.fromString(json['paymentMode']?.toString()),
      paymentStatus:
          PaymentStatus.fromString(json['paymentStatus']?.toString()),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      startedAt: DateTime.tryParse(json['startedAt']?.toString() ?? ''),
      endedAt: DateTime.tryParse(json['endedAt']?.toString() ?? ''),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salonId': salonId,
      'salonName': salonName,
      'worker': worker?.toJson(),
      'orderType': orderType.name,
      'services': services.map((e) => e.toJson()).toList(),
      'address': address?.toJson(),
      'slotStart': slotStart.toIso8601String(),
      'status': status.apiValue,
      'paymentMode': paymentMode.name,
      'paymentStatus': paymentStatus.name,
      'totalAmount': totalAmount,
      'startedAt': startedAt?.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
    };
  }
}
