enum UserRole {
  shop,
  worker,
  customer;

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'shop':
        return UserRole.shop;
      case 'worker':
        return UserRole.worker;
      default:
        return UserRole.customer;
    }
  }
}

enum Gender {
  men,
  women,
  unisex;

  static Gender fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'men':
        return Gender.men;
      case 'women':
        return Gender.women;
      default:
        return Gender.unisex;
    }
  }
}

enum ServiceAvailability {
  salon,
  home,
  both;

  static ServiceAvailability fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'salon':
        return ServiceAvailability.salon;
      case 'home':
        return ServiceAvailability.home;
      default:
        return ServiceAvailability.both;
    }
  }
}

enum OrderType {
  salon,
  home;

  static OrderType fromString(String? value) {
    return value?.toLowerCase() == 'home' ? OrderType.home : OrderType.salon;
  }
}

enum BookingStatus {
  requested,
  accepted,
  onTheWay,
  arrived,
  inProgress,
  completed,
  cancelled,
  rejected;

  String get apiValue {
    switch (this) {
      case BookingStatus.onTheWay:
        return 'on_the_way';
      case BookingStatus.inProgress:
        return 'in_progress';
      default:
        return name;
    }
  }

  static BookingStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'accepted':
        return BookingStatus.accepted;
      case 'on_the_way':
      case 'ontheway':
        return BookingStatus.onTheWay;
      case 'arrived':
        return BookingStatus.arrived;
      case 'in_progress':
      case 'inprogress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'rejected':
        return BookingStatus.rejected;
      default:
        return BookingStatus.requested;
    }
  }
}

enum PaymentMode {
  upi,
  card,
  wallet,
  cash;

  static PaymentMode fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'upi':
        return PaymentMode.upi;
      case 'card':
        return PaymentMode.card;
      case 'wallet':
        return PaymentMode.wallet;
      default:
        return PaymentMode.cash;
    }
  }
}

enum PaymentStatus {
  pending,
  paid,
  refunded;

  static PaymentStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'paid':
        return PaymentStatus.paid;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }
}

enum AttendanceStatus { present, absent, late, onLeave, halfDay }

enum LeaveStatus { pending, approved, rejected }

enum QrType {
  start,
  end;

  static QrType fromString(String? value) {
    return value?.toLowerCase() == 'end' ? QrType.end : QrType.start;
  }
}
