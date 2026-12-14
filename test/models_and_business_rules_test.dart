import 'package:flutter_test/flutter_test.dart';
import 'package:pandeglangtrip_mobile/config/api_config.dart';
import 'package:pandeglangtrip_mobile/models/booking_model.dart';
import 'package:pandeglangtrip_mobile/models/coupon_model.dart';
import 'package:pandeglangtrip_mobile/models/destination_model.dart';
import 'package:pandeglangtrip_mobile/models/tour_model.dart';
import 'package:pandeglangtrip_mobile/models/user_model.dart';

void main() {
  test('ApiConfig contains all 9 CBF interests and 5 payment channels', () {
    expect(ApiConfig.cbfInterests, [
      'Pantai',
      'Alam',
      'Petualangan',
      'Budaya',
      'Sejarah',
      'Snorkeling',
      'Keluarga',
      'Trekking',
      'Kuliner',
    ]);

    expect(ApiConfig.paymentMethods, [
      'QRIS',
      'DANA',
      'OVO',
      'GOPAY',
      'TRANSFER_BANK',
    ]);
  });

  test('UserModel parses role wisatawan accurately', () {
    final wisatawan = UserModel.fromJson({
      'id': 10,
      'name': 'Jamal',
      'email': 'jamal@gmail.com',
      'role': 'wisatawan',
      'phone': '0812345',
      'address': 'Pandeglang',
    });
    expect(wisatawan.isWisatawan, isTrue);

    final pengelola = UserModel.fromJson({
      'id': 1,
      'name': 'Pengelola',
      'email': 'owner@example.com',
      'role': 'pengelola',
    });
    expect(pengelola.isWisatawan, isFalse);
  });

  test('DestinationModel parses CBF score, reason, and visit_date schedule', () {
    final dest = DestinationModel.fromJson({
      'id': 1,
      'name': 'Pantai Carita',
      'category': 'Pantai',
      'location': 'Carita, Pandeglang',
      'description': 'Pantai pasir putih untuk berenang.',
      'price': 25000,
      'available_quota': 100,
      'recommendation_score': 87,
      'recommendation_reason': 'Cocok pada: renang, pasir, pantai',
      'schedules': [
        {
          'id': 5,
          'visit_date': '2026-12-20',
          'open_time': '08:00:00',
          'close_time': '17:00:00',
          'label': '20 Dec 2026 · 08:00–17:00',
          'quota': 100,
          'remaining_quota': 98,
        },
      ],
    });

    expect(dest.recommendationScore, 87);
    expect(dest.recommendationReason, contains('renang'));
    expect(dest.schedules.first.visitDate, '2026-12-20');
    expect(dest.schedules.first.remainingQuota, 98);
  });

  test('TourModel parses start_date schedule and guide info', () {
    final tour = TourModel.fromJson({
      'id': 2,
      'name': 'Ujung Kulon Explorer',
      'description': 'Eksplorasi Taman Nasional.',
      'price': 750000,
      'duration': '2 Hari 1 Malam',
      'guide_name': 'Kang Dedi',
      'itinerary': 'Hari 1 snorkeling, Hari 2 trekking',
      'available_quota': 20,
      'schedules': [
        {
          'id': 9,
          'start_date': '2026-12-25',
          'end_date': '2026-12-26',
          'departure_time': '07:00:00',
          'label': '25 Dec 2026 · 07:00',
          'quota': 20,
          'remaining_quota': 18,
        },
      ],
    });

    expect(tour.guideName, 'Kang Dedi');
    expect(tour.schedules.first.startDate, '2026-12-25');
    expect(tour.schedules.first.remainingQuota, 18);
  });

  test('BookingModel enforces cancel ONLY for PENDING status (FK-05)', () {
    final pending = BookingModel.fromJson({
      'id': 1,
      'booking_code': 'PT-261209-ABC',
      'bookable_type': 'destination',
      'bookable_id': 1,
      'schedule_type': 'destination_schedule',
      'schedule_id': 5,
      'quantity': 2,
      'total_price': 50000,
      'status': 'PENDING',
    });
    expect(pending.isPending, isTrue);
    expect(pending.canBeCancelled, isTrue);

    final paid = BookingModel.fromJson({
      'id': 2,
      'booking_code': 'PT-261209-DEF',
      'bookable_type': 'tour',
      'bookable_id': 2,
      'schedule_type': 'tour_schedule',
      'schedule_id': 9,
      'quantity': 1,
      'total_price': 750000,
      'status': 'PAID',
    });
    expect(paid.isPaid, isTrue);
    expect(paid.canBeCancelled, isFalse);

    final cancelled = BookingModel.fromJson({
      'id': 3,
      'booking_code': 'PT-261209-GHI',
      'bookable_type': 'destination',
      'bookable_id': 1,
      'schedule_type': 'destination_schedule',
      'schedule_id': 5,
      'quantity': 1,
      'total_price': 25000,
      'status': 'CANCELLED',
    });
    expect(cancelled.isCancelled, isTrue);
    expect(cancelled.canBeCancelled, isFalse);
  });

  test('CouponModel calculates FIXED/PERCENT discounts and checks S&K eligibility', () {
    final ovoCoupon = CouponModel.fromJson({
      'id': 1,
      'code': 'OVO50K',
      'title': 'Diskon OVO Rp 50.000',
      'discount_type': 'FIXED',
      'discount_value': 50000,
      'min_transaction': 500000,
      'payment_method': 'OVO',
      'applies_to': 'ALL',
      'quota': 50,
      'claimed_count': 42,
      'remaining_quota': 8,
      'is_active': true,
      'is_claimable': true,
      'is_nearly_out': true,
      'is_claimed_by_user': true,
      'user_coupon_status': 'CLAIMED',
    });

    expect(ovoCoupon.isNearlyOut, isTrue);
    expect(ovoCoupon.isClaimedReady, isTrue);
    expect(
      ovoCoupon.checkEligibility(productType: 'destination', subtotal: 50000).eligible,
      isFalse,
    );
    expect(
      ovoCoupon.checkEligibility(productType: 'tour', subtotal: 750000).eligible,
      isTrue,
    );
    expect(ovoCoupon.calculateDiscount(750000), 50000);

    final percentCoupon = CouponModel.fromJson({
      'id': 2,
      'code': 'PANTAI20',
      'title': 'Diskon 20%',
      'discount_type': 'PERCENT',
      'discount_value': 20,
      'max_discount': 50000,
      'min_transaction': 50000,
      'applies_to': 'DESTINATION',
      'quota': 100,
      'claimed_count': 15,
      'remaining_quota': 85,
      'is_active': true,
      'is_claimable': true,
      'is_nearly_out': false,
      'is_claimed_by_user': false,
    });

    expect(
      percentCoupon.checkEligibility(productType: 'tour', subtotal: 750000).eligible,
      isFalse,
    );
    expect(
      percentCoupon.checkEligibility(productType: 'destination', subtotal: 100000).eligible,
      isTrue,
    );
    expect(percentCoupon.calculateDiscount(100000), 20000);
    expect(percentCoupon.calculateDiscount(500000), 50000); // capped at maxDiscount
  });
}
