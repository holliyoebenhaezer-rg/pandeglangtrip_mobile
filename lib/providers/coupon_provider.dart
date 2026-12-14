import 'package:flutter/foundation.dart';
import '../models/coupon_model.dart';
import '../services/api_service.dart';

class CouponProvider extends ChangeNotifier {
  final ApiService api;

  List<CouponModel> _deals = [];
  CouponModel? _myCoupon;
  String? _myCouponStatus;
  String _selectedFilter = 'ALL'; // ALL, DESTINATION, TOUR, PAYMENT_ONLY
  bool _loading = false;
  int? _claimingId;
  String? _error;

  CouponProvider(this.api);

  List<CouponModel> get deals => _deals;
  CouponModel? get myCoupon => _myCoupon;
  String? get myCouponStatus => _myCouponStatus;
  String get selectedFilter => _selectedFilter;
  bool get loading => _loading;
  int? get claimingId => _claimingId;
  String? get error => _error;

  CouponModel? get activeClaimedCoupon =>
      (_myCoupon != null && _myCouponStatus == 'CLAIMED') ? _myCoupon : null;

  List<CouponModel> get filteredDeals {
    switch (_selectedFilter) {
      case 'DESTINATION':
        return _deals
            .where((d) => d.appliesTo == 'ALL' || d.appliesTo == 'DESTINATION')
            .toList();
      case 'TOUR':
        return _deals
            .where((d) => d.appliesTo == 'ALL' || d.appliesTo == 'TOUR')
            .toList();
      case 'PAYMENT_ONLY':
        return _deals
            .where((d) => d.paymentMethod != null && d.paymentMethod!.isNotEmpty)
            .toList();
      default:
        return _deals;
    }
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> fetchDeals() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.getJson('/deals');
      final list = res['data'] as List<dynamic>? ?? [];
      _deals = list
          .whereType<Map>()
          .map((e) => CouponModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyCoupon() async {
    try {
      final res = await api.getJson('/my-coupon');
      final raw = res['data'];
      _myCoupon = raw is Map
          ? CouponModel.fromJson(Map<String, dynamic>.from(raw))
          : null;
      _myCouponStatus = res['coupon_status']?.toString();
      notifyListeners();
    } catch (_) {
      // Abaikan jika belum login atau sesi berakhir.
    }
  }

  Future<CouponModel> claimCoupon(int couponId) async {
    _claimingId = couponId;
    _error = null;
    notifyListeners();

    try {
      final res = await api.postJson('/deals/$couponId/claim');
      final claimed = CouponModel.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _myCoupon = claimed;
      _myCouponStatus = claimed.userCouponStatus ?? 'CLAIMED';

      final idx = _deals.indexWhere((d) => d.id == claimed.id);
      if (idx >= 0) {
        _deals[idx] = claimed;
      }
      await fetchDeals();
      return claimed;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _claimingId = null;
      notifyListeners();
    }
  }
}
