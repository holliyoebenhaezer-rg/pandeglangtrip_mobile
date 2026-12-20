import 'package:flutter/foundation.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/dashboard_pengelola_model.dart';

class DashboardPengelolaProvider extends ChangeNotifier {
  final ApiService api;

  DashboardPengelolaModel? _dashboard;
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  DashboardPengelolaProvider(this.api);

  // Mengambil data dashboard.
  DashboardPengelolaModel? get dashboard => _dashboard;

  // Mengetahui status pemuatan data.
  bool get loading => _loading;

  // Menampilkan pesan kesalahan.
  String? get error => _error;

  // Mengambil data dashboard dari REST API Laravel.
  Future<void> loadDashboard() async {
    if (_loading || _disposed) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await api.getJson('/pengelola/dashboard');

      if (_disposed) return;

      _dashboard = DashboardPengelolaModel.fromJson(response);
    } on ApiException catch (e) {
      if (_disposed) return;

      _error = e.message;
    } catch (_) {
      if (_disposed) return;

      _error =
          'Data dashboard tidak dapat dimuat. '
          'Silakan coba kembali.';
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // Memuat ulang data dashboard.
  Future<void> refreshDashboard() async {
    await loadDashboard();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
