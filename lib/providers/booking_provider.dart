import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../services/api_service.dart';
import '../utils/pdf_opener.dart';

class BookingProvider extends ChangeNotifier {
  final ApiService api;

  List<BookingModel> _bookings = [];
  String? _statusFilter; // null = Semua, atau 'PENDING', 'PAID', 'CANCELLED'
  bool _loadingList = false;
  bool _submitting = false;
  String? _error;

  BookingProvider(this.api);

  List<BookingModel> get bookings => _bookings;
  String? get statusFilter => _statusFilter;
  bool get loadingList => _loadingList;
  bool get submitting => _submitting;
  String? get error => _error;

  Future<void> fetchBookings({String? status}) async {
    _statusFilter = status;
    _loadingList = true;
    _error = null;
    notifyListeners();

    try {
      final qp = <String, dynamic>{};
      if (status != null && status.isNotEmpty) {
        qp['status'] = status;
      }
      final res = await api.getJson('/bookings', queryParameters: qp);
      final list = res['data'] as List<dynamic>? ?? [];
      _bookings = list
          .whereType<Map>()
          .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loadingList = false;
      notifyListeners();
    }
  }

  Future<BookingModel> fetchBookingDetail(int id) async {
    final res = await api.getJson('/bookings/$id');
    final parsed = BookingModel.fromJson(
      Map<String, dynamic>.from(res['data'] as Map),
    );
    _upsertLocal(parsed);
    return parsed;
  }

  Future<BookingModel> createDestinationBooking({
    required int destinationId,
    required int scheduleId,
    required int quantity,
    int? couponId,
  }) async {
    return _submitBooking(
      '/destinations/$destinationId/bookings',
      scheduleId: scheduleId,
      quantity: quantity,
      couponId: couponId,
    );
  }

  Future<BookingModel> createTourBooking({
    required int tourId,
    required int scheduleId,
    required int quantity,
    int? couponId,
  }) async {
    return _submitBooking(
      '/tours/$tourId/bookings',
      scheduleId: scheduleId,
      quantity: quantity,
      couponId: couponId,
    );
  }

  Future<BookingModel> _submitBooking(
    String path, {
    required int scheduleId,
    required int quantity,
    int? couponId,
  }) async {
    _submitting = true;
    _error = null;
    notifyListeners();

    try {
      final payload = <String, dynamic>{
        'schedule_id': scheduleId,
        'quantity': quantity,
      };
      if (couponId != null) {
        payload['coupon_id'] = couponId;
      }
      final res = await api.postJson(path, data: payload);
      final booking = BookingModel.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _upsertLocal(booking);
      return booking;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<BookingModel> confirmPayment({
    required int bookingId,
    required String paymentMethod,
  }) async {
    _submitting = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.postJson('/bookings/$bookingId/payment', data: {
        'payment_method': paymentMethod,
      });
      final booking = BookingModel.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _upsertLocal(booking);
      return booking;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<BookingModel> cancelBooking(int bookingId) async {
    _submitting = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.postJson('/bookings/$bookingId/cancel');
      final booking = BookingModel.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _upsertLocal(booking);
      return booking;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<String> downloadAndOpenETicketPdf(BookingModel booking) async {
    if (!booking.isPaid) {
      throw Exception('E-Ticket PDF hanya tersedia untuk pemesanan berstatus PAID.');
    }
    final bytes = await api.downloadPdfBytes('/bookings/${booking.id}/ticket.pdf');
    if (bytes.length < 4 || String.fromCharCodes(bytes.take(4)) != '%PDF') {
      throw Exception('Respons server bukan berkas PDF yang valid.');
    }

    return openPdfBytes(bytes, 'ETicket-${booking.bookingCode}.pdf');
  }

  void _upsertLocal(BookingModel item) {
    final idx = _bookings.indexWhere((b) => b.id == item.id);
    if (idx >= 0) {
      _bookings[idx] = item;
    } else {
      _bookings.insert(0, item);
    }
    notifyListeners();
  }
}
