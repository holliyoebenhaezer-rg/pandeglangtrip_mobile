import 'package:flutter/foundation.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/jadwal_tiket_model.dart';

class JadwalTiketProvider extends ChangeNotifier {
  final ApiService api;

  JadwalTiketProvider(this.api);

  static const String _endpoint = '/pengelola/jadwal-tiket';

  List<JadwalDestinasiModel> _daftarDestinasi = [];

  bool _loading = false;
  bool _disposed = false;

  String? _error;

  int _currentPage = 1;
  int _lastPage = 1;
  int _totalDestinasi = 0;

  List<JadwalDestinasiModel> get daftarDestinasi =>
      List.unmodifiable(_daftarDestinasi);

  bool get loading => _loading;

  String? get error => _error;

  int get currentPage => _currentPage;

  int get lastPage => _lastPage;

  int get totalDestinasi => _totalDestinasi;

  // Mengambil daftar destinasi milik pengelola.
  Future<void> loadDestinasi({int page = 1}) async {
    if (_loading || _disposed) return;

    _loading = true;
    _error = null;

    notifyListeners();

    try {
      final response = await api.getJson(
        _endpoint,
        queryParameters: {'page': page},
      );

      if (_disposed) return;

      final data = response['data'] as List;

      final pagination = Map<String, dynamic>.from(
        response['pagination'] as Map,
      );

      _daftarDestinasi = data
          .map(
            (item) => JadwalDestinasiModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

      _currentPage = (pagination['current_page'] as num).toInt();

      _lastPage = (pagination['last_page'] as num).toInt();

      _totalDestinasi = (pagination['total'] as num).toInt();
    } on ApiException catch (e) {
      if (_disposed) return;

      _error = e.message;
    } catch (_) {
      if (_disposed) return;

      _error = 'Daftar destinasi gagal dimuat.';
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // Memuat ulang daftar destinasi.
  Future<void> refreshDestinasi() async {
    await loadDestinasi(page: _currentPage);
  }

  // Membuka halaman berikutnya.
  Future<void> halamanBerikutnya() async {
    if (_currentPage < _lastPage) {
      await loadDestinasi(page: _currentPage + 1);
    }
  }

  // Membuka halaman sebelumnya.
  Future<void> halamanSebelumnya() async {
    if (_currentPage > 1) {
      await loadDestinasi(page: _currentPage - 1);
    }
  }

  // Mengambil foto destinasi melalui API UC-03.
  Future<Uint8List> ambilFoto(int idDestinasi) {
    return api.getImageBytes(
      '/pengelola/tiket-destinasi/$idDestinasi/media/foto',
    );
  }

  // Mengambil daftar periode jadwal.
  Future<DaftarJadwalModel> ambilDaftarJadwal(int idDestinasi) async {
    final response = await api.getJson('$_endpoint/$idDestinasi');

    return DaftarJadwalModel.fromJson(response);
  }

  // Mengambil detail jadwal.
  Future<JadwalTiketModel> ambilDetail(int idDestinasi, int idJadwal) async {
    final response = await api.getJson('$_endpoint/$idDestinasi/$idJadwal');

    return JadwalTiketModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // Menambahkan jadwal operasional.
  Future<String> tambahJadwal({
    required int idDestinasi,
    required Map<String, dynamic> data,
  }) async {
    final response = await api.postJson('$_endpoint/$idDestinasi', data: data);

    return response['message'].toString();
  }

  // Memperbarui jadwal operasional.
  Future<String> ubahJadwal({
    required int idDestinasi,
    required int idJadwal,
    required Map<String, dynamic> data,
  }) async {
    final response = await api.putJson(
      '$_endpoint/$idDestinasi/$idJadwal',
      data: data,
    );

    return response['message'].toString();
  }

  // Memeriksa dampak penghapusan.
  Future<KonfirmasiHapusJadwalModel> konfirmasiHapus({
    required int idDestinasi,
    required int idJadwal,
  }) async {
    final response = await api.getJson(
      '$_endpoint/$idDestinasi/$idJadwal/konfirmasi-hapus',
    );

    return KonfirmasiHapusJadwalModel.fromJson(response);
  }

  // Menghapus jadwal setelah disetujui pengelola.
  Future<String> hapusJadwal({
    required int idDestinasi,
    required int idJadwal,
    required bool konfirmasi,
  }) async {
    final response = await api.deleteJson(
      '$_endpoint/$idDestinasi/$idJadwal',
      data: {'konfirmasi': konfirmasi},
    );

    return response['message'].toString();
  }

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}
