class BookingCouponSummary {
  final int id;
  final String code;
  final String title;
  final String discountType;
  final double discountValue;
  final double? maxDiscount;
  final double minTransaction;
  final String? paymentMethod;
  final String appliesTo;

  const BookingCouponSummary({
    required this.id,
    required this.code,
    required this.title,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    required this.minTransaction,
    this.paymentMethod,
    required this.appliesTo,
  });

  factory BookingCouponSummary.fromJson(Map<String, dynamic> json) {
    return BookingCouponSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      discountType: (json['discount_type'] ?? 'FIXED').toString(),
      discountValue: _toDouble(json['discount_value']),
      maxDiscount: json['max_discount'] != null
          ? _toDouble(json['max_discount'])
          : null,
      minTransaction: _toDouble(json['min_transaction']),
      paymentMethod: json['payment_method']?.toString(),
      appliesTo: (json['applies_to'] ?? 'ALL').toString(),
    );
  }
}

class CouponEligibilityResult {
  final bool eligible;
  final String? reason;

  const CouponEligibilityResult({required this.eligible, this.reason});
}

class CouponModel {
  final int id;
  final String code;
  final String title;
  final String? terms;
  final String discountType;
  final double discountValue;
  final double? maxDiscount;
  final double minTransaction;
  final String? paymentMethod;
  final String appliesTo;
  final int quota;
  final int claimedCount;
  final int remainingQuota;
  final String? validFrom;
  final String? validUntil;
  final bool isActive;
  final bool isClaimable;
  final bool isNearlyOut;
  final bool isClaimedByUser;
  final String? userCouponStatus;

  const CouponModel({
    required this.id,
    required this.code,
    required this.title,
    this.terms,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    required this.minTransaction,
    this.paymentMethod,
    required this.appliesTo,
    required this.quota,
    required this.claimedCount,
    required this.remainingQuota,
    this.validFrom,
    this.validUntil,
    required this.isActive,
    required this.isClaimable,
    required this.isNearlyOut,
    required this.isClaimedByUser,
    this.userCouponStatus,
  });

  bool get isPercent => discountType == 'PERCENT';
  bool get isClaimedReady => isClaimedByUser && userCouponStatus == 'CLAIMED';
  bool get isUsedByUser => isClaimedByUser && userCouponStatus == 'USED';

  double get quotaProgress {
    if (quota <= 0) return 1.0;
    return (claimedCount / quota).clamp(0.0, 1.0);
  }

  String get appliesToLabel {
    switch (appliesTo) {
      case 'DESTINATION':
        return 'Khusus Tiket Destinasi';
      case 'TOUR':
        return 'Khusus Paket Tur';
      default:
        return 'Destinasi & Paket Tur';
    }
  }

  String get discountLabel {
    if (isPercent) {
      final pct = discountValue % 1 == 0
          ? discountValue.toInt().toString()
          : discountValue.toStringAsFixed(1);
      return 'Diskon $pct%';
    }
    final value = discountValue.round();
    if (value >= 1000) {
      return 'Hemat Rp ${_formatThousands(value)}';
    }
    return 'Hemat Rp $value';
  }

  double calculateDiscount(double subtotal) {
    if (subtotal <= 0) return 0.0;
    double discount;
    if (isPercent) {
      discount = subtotal * (discountValue / 100.0);
      if (maxDiscount != null && maxDiscount! > 0 && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
    } else {
      discount = discountValue;
    }
    if (discount > subtotal) discount = subtotal;
    if (discount < 0) discount = 0.0;
    return discount;
  }

  CouponEligibilityResult checkEligibility({
    required String productType,
    required double subtotal,
  }) {
    if (userCouponStatus == 'USED') {
      return const CouponEligibilityResult(
        eligible: false,
        reason: 'Kupon ini sudah terpakai pada transaksi lunas.',
      );
    }

    final normalizedType =
        productType.toLowerCase() == 'tour' ? 'TOUR' : 'DESTINATION';
    if (appliesTo != 'ALL' && appliesTo != normalizedType) {
      return CouponEligibilityResult(
        eligible: false,
        reason: 'Kupon $code hanya berlaku untuk $appliesToLabel.',
      );
    }

    if (subtotal < minTransaction) {
      return CouponEligibilityResult(
        eligible: false,
        reason:
            'Minimal transaksi Rp ${_formatThousands(minTransaction.round())} belum terpenuhi.',
      );
    }

    return const CouponEligibilityResult(eligible: true);
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      terms: json['terms']?.toString(),
      discountType: (json['discount_type'] ?? 'FIXED').toString(),
      discountValue: _toDouble(json['discount_value']),
      maxDiscount: json['max_discount'] != null
          ? _toDouble(json['max_discount'])
          : null,
      minTransaction: _toDouble(json['min_transaction']),
      paymentMethod: json['payment_method']?.toString(),
      appliesTo: (json['applies_to'] ?? 'ALL').toString(),
      quota: (json['quota'] as num?)?.toInt() ?? 0,
      claimedCount: (json['claimed_count'] as num?)?.toInt() ?? 0,
      remainingQuota: (json['remaining_quota'] as num?)?.toInt() ?? 0,
      validFrom: json['valid_from']?.toString(),
      validUntil: json['valid_until']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      isClaimable: json['is_claimable'] == true || json['is_claimable'] == 1,
      isNearlyOut: json['is_nearly_out'] == true || json['is_nearly_out'] == 1,
      isClaimedByUser:
          json['is_claimed_by_user'] == true ||
          json['is_claimed_by_user'] == 1,
      userCouponStatus: json['user_coupon_status']?.toString(),
    );
  }
}

double _toDouble(dynamic raw) {
  if (raw is num) return raw.toDouble();
  return double.tryParse(raw?.toString() ?? '0') ?? 0.0;
}

String _formatThousands(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write('.');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}
