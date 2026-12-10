import '../../../base/base_data_model.dart';
import '../../services/models/service_model.dart';

class CartItemModel extends BaseDataModel {
  const CartItemModel({
    required this.service,
    this.quantity = 1,
  });

  final ServiceModel service;
  final int quantity;

  CartItemModel copyWith({ServiceModel? service, int? quantity}) {
    return CartItemModel(
      service: service ?? this.service,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      service: ServiceModel.fromJson(
        Map<String, dynamic>.from(json['service'] ?? {}),
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'service': service.toJson(),
      'quantity': quantity,
    };
  }
}

class CartModel extends BaseDataModel {
  const CartModel({
    required this.salonId,
    this.items = const [],
    this.couponCode,
    this.subtotal = 0.0,
    this.travelFee = 0.0,
    this.tax = 0.0,
    this.discount = 0.0,
    this.total = 0.0,
  });

  final String salonId;
  final List<CartItemModel> items;
  final String? couponCode;
  final double subtotal;
  final double travelFee;
  final double tax;
  final double discount;
  final double total;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      salonId: (json['salonId'] ?? '').toString(),
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      couponCode: json['couponCode']?.toString(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      travelFee: (json['travelFee'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'salonId': salonId,
      'items': items.map((e) => e.toJson()).toList(),
      'couponCode': couponCode,
      'subtotal': subtotal,
      'travelFee': travelFee,
      'tax': tax,
      'discount': discount,
      'total': total,
    };
  }
}
