import 'coupon_model.dart';

class PaymentModel {
  final int id;
  final String paymentMethod;
  final double amount;
  final String status;
  final String? paidAt;

  const PaymentModel({
    required this.id,
    required this.paymentMethod,
    required this.amount,
    required this.status,
    this.paidAt,
  });

  bool get isPaid => status == 'PAID';

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;

    return PaymentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      paymentMethod: (json['payment_method'] ?? 'QRIS').toString(),
      amount: parsedAmount,
      status: (json['status'] ?? 'UNPAID').toString(),
      paidAt: json['paid_at']?.toString(),
    );
  }
}

class BookingBookableSummary {
  final int id;
  final String name;
  final String location;
  final double price;
  final String? imageUrl;
  final String? duration;
  final String? guideName;

  const BookingBookableSummary({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    this.imageUrl,
    this.duration,
    this.guideName,
  });

  factory BookingBookableSummary.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '0') ?? 0.0;

    return BookingBookableSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '-').toString(),
      location: (json['location'] ?? 'Kabupaten Pandeglang, Banten').toString(),
      price: parsedPrice,
      imageUrl: json['image_url']?.toString(),
      duration: json['duration']?.toString(),
      guideName: json['guide_name']?.toString(),
    );
  }
}

class BookingScheduleSummary {
  final int id;
  final String label;
  final String? visitDate;
  final String? startDate;
  final String? endDate;
  final int remainingQuota;

  const BookingScheduleSummary({
    required this.id,
    required this.label,
    this.visitDate,
    this.startDate,
    this.endDate,
    required this.remainingQuota,
  });

  factory BookingScheduleSummary.fromJson(Map<String, dynamic> json) {
    return BookingScheduleSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? '-').toString(),
      visitDate: json['visit_date']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      remainingQuota: (json['remaining_quota'] as num?)?.toInt() ?? 0,
    );
  }
}

class BookingModel {
  final int id;
  final String bookingCode;
  final int? couponId;
  final String bookableType;
  final int bookableId;
  final String scheduleType;
  final int scheduleId;
  final int quantity;
  final double subtotalPrice;
  final double discountAmount;
  final double totalPrice;
  final String status;
  final String? createdAt;
  final String? userName;
  final BookingCouponSummary? coupon;
  final BookingBookableSummary? bookable;
  final BookingScheduleSummary? schedule;
  final PaymentModel? payment;

  const BookingModel({
    required this.id,
    required this.bookingCode,
    this.couponId,
    required this.bookableType,
    required this.bookableId,
    required this.scheduleType,
    required this.scheduleId,
    required this.quantity,
    this.subtotalPrice = 0,
    this.discountAmount = 0,
    required this.totalPrice,
    required this.status,
    this.createdAt,
    this.userName,
    this.coupon,
    this.bookable,
    this.schedule,
    this.payment,
  });

  bool get isPending => status == 'PENDING';
  bool get isPaid => status == 'PAID';
  bool get isCancelled => status == 'CANCELLED';
  bool get isTour => bookableType == 'tour';
  bool get hasDiscount => discountAmount > 0;

  /// Aturan bisnis FK-05: tombol pembatalan HANYA aktif untuk status PENDING.
  bool get canBeCancelled => status == 'PENDING';

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final rawTotal = json['total_price'];
    final parsedTotal = rawTotal is num
        ? rawTotal.toDouble()
        : double.tryParse(rawTotal?.toString() ?? '0') ?? 0.0;

    final rawSubtotal = json['subtotal_price'];
    final parsedSubtotal = rawSubtotal is num
        ? rawSubtotal.toDouble()
        : (double.tryParse(rawSubtotal?.toString() ?? '') ?? parsedTotal);

    final rawDiscount = json['discount_amount'];
    final parsedDiscount = rawDiscount is num
        ? rawDiscount.toDouble()
        : double.tryParse(rawDiscount?.toString() ?? '0') ?? 0.0;

    return BookingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: (json['booking_code'] ?? '').toString(),
      couponId: (json['coupon_id'] as num?)?.toInt(),
      bookableType: (json['bookable_type'] ?? 'destination').toString(),
      bookableId: (json['bookable_id'] as num?)?.toInt() ?? 0,
      scheduleType: (json['schedule_type'] ?? '').toString(),
      scheduleId: (json['schedule_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      subtotalPrice: parsedSubtotal > 0 ? parsedSubtotal : parsedTotal,
      discountAmount: parsedDiscount,
      totalPrice: parsedTotal,
      status: (json['status'] ?? 'PENDING').toString(),
      createdAt: json['created_at']?.toString(),
      userName: json['user_name']?.toString(),
      coupon: json['coupon'] is Map
          ? BookingCouponSummary.fromJson(
              Map<String, dynamic>.from(json['coupon'] as Map),
            )
          : null,
      bookable: json['bookable'] is Map
          ? BookingBookableSummary.fromJson(
              Map<String, dynamic>.from(json['bookable'] as Map),
            )
          : null,
      schedule: json['schedule'] is Map
          ? BookingScheduleSummary.fromJson(
              Map<String, dynamic>.from(json['schedule'] as Map),
            )
          : null,
      payment: json['payment'] is Map
          ? PaymentModel.fromJson(
              Map<String, dynamic>.from(json['payment'] as Map),
            )
          : null,
    );
  }
}
