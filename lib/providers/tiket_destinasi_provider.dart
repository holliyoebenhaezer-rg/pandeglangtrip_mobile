import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/tiket_destinasi_model.dart';

class TiketDestinasiProvider extends ChangeNotifier {
  final ApiService api;

  TiketDestinasiProvider(this.api);

  List<TiketDestinasiModel> _daftar = [];

  StatistikTiketDestinasi? _statistik;
  PaginationTiketDestinasi? _pagination;

  bool _loading = false;
  bool _disposed = false;

  String? _error;
  String _kataKunci = '';
  String _filterStatus = '';

  List<TiketDestinasiModel> get daftar => List.unmodifiable(_daftar);

  StatistikTiketDestinasi? get statistik => _statistik;

  PaginationTiketDestinasi? get pagination => _pagination;

  bool get loading => _loading;

  String? get error => _error;

  String get kataKunci => _kataKunci;

  String get filterStatus => _filterStatus;

  static const _endpoint = '/pengelola/tiket-destinasi';

  // Mengambil daftar destinasi dan statistik.
  Future<void> loadDestinasi({
    String? kataKunci,
    String? status,
    int page = 1,
  }) async {
    if (_loading || _disposed) return;

    if (kataKunci != null) {
      _kataKunci = kataKunci.trim();
    }

    if (status != null) {
      _filterStatus = status;
    }

    _loading = true;
    _error = null;

    notifyListeners();

    try {
      final response = await api.getJson(
        _endpoint,
        queryParameters: {
          'page': page,
          if (_kataKunci.isNotEmpty) 'q': _kataKunci,
          if (_filterStatus.isNotEmpty) 'status': _filterStatus,
        },
      );

      if (_disposed) return;

      final rawData = response['data'] as List;

      final daftarBaru = rawData.map((item) {
        return TiketDestinasiModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      final statistikBaru = StatistikTiketDestinasi.fromJson(
        Map<String, dynamic>.from(response['statistik'] as Map),
      );

      final paginationBaru = PaginationTiketDestinasi.fromJson(
        Map<String, dynamic>.from(response['pagination'] as Map),
      );

      _daftar = daftarBaru;
      _statistik = statistikBaru;
      _pagination = paginationBaru;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e.message;
    } catch (_) {
      if (_disposed) return;

      _error =
          'Daftar destinasi gagal dimuat. '
          'Silakan coba kembali.';
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // Memuat ulang daftar saat ini.
  Future<void> refreshDestinasi() async {
    await loadDestinasi(page: _pagination?.currentPage ?? 1);
  }

  // Pencarian destinasi.
  Future<void> cariDestinasi(String kataKunci) async {
    await loadDestinasi(kataKunci: kataKunci, page: 1);
  }

  // Filter status publikasi.
  Future<void> filterDestinasi(String status) async {
    await loadDestinasi(status: status, page: 1);
  }

  // Mengambil detail destinasi.
  Future<TiketDestinasiModel> ambilDetail(int id) async {
    final response = await api.getJson('$_endpoint/$id');

    return TiketDestinasiModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // Menyimpan destinasi baru sebagai Draft.
  Future<TiketDestinasiModel> simpanDraft({
    required Map<String, dynamic> data,
    PlatformFile? foto,
    PlatformFile? video,
  }) async {
    final formData = await _buatFormData(data: data, foto: foto, video: video);

    final response = await api.postMultipart(_endpoint, data: formData);

    return TiketDestinasiModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // Mengubah informasi dan media.
  Future<void> ubahInformasi({
    required int id,
    required Map<String, dynamic> data,
    PlatformFile? foto,
    PlatformFile? video,
  }) async {
    final formData = await _buatFormData(data: data, foto: foto, video: video);

    await api.postMultipart('$_endpoint/$id/ubah/informasi', data: formData);
  }

  // Mengubah informasi tiket.
  Future<void> ubahTiket({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    await api.postJson('$_endpoint/$id/ubah/tiket', data: data);
  }

  // Menyiapkan data dan berkas media.
  Future<FormData> _buatFormData({
    required Map<String, dynamic> data,
    PlatformFile? foto,
    PlatformFile? video,
  }) async {
    return FormData.fromMap({
      ...data,
      if (foto != null)
        'foto': MultipartFile.fromBytes(
          await foto.readAsBytes(),
          filename: foto.name,
        ),
      if (video != null)
        'video': MultipartFile.fromBytes(
          await video.readAsBytes(),
          filename: video.name,
        ),
    });
  }

  // Mengambil foto destinasi.
  // Mengambil video destinasi.
  Future<({Uint8List bytes, String mimeType})> ambilVideo(int id) {
    return api.getVideoBytes('/pengelola/tiket-destinasi/$id/media/video');
  }

  Future<Uint8List> ambilFoto(int id) {
    return api.getImageBytes('$_endpoint/$id/media/foto');
  }

  // Mempublikasikan destinasi.
  Future<String> publikasikan(int id) async {
    final response = await api.postJson('$_endpoint/$id/publikasikan');

    return response['message']?.toString() ??
        'Destinasi berhasil dipublikasikan.';
  }

  // Menonaktifkan destinasi.
  Future<String> nonaktifkan(int id) async {
    final response = await api.postJson('$_endpoint/$id/nonaktifkan');

    return response['message']?.toString() ??
        'Destinasi berhasil dinonaktifkan.';
  }

  // Mengaktifkan kembali destinasi.
  Future<String> aktifkanKembali(int id) async {
    final response = await api.postJson('$_endpoint/$id/aktifkan-kembali');

    return response['message']?.toString() ??
        'Destinasi berhasil diaktifkan kembali.';
  }

  // Memeriksa ketentuan penghapusan berdasarkan backend.
  Future<Map<String, dynamic>> konfirmasiHapus(int id) async {
    final response = await api.getJson('$_endpoint/$id/konfirmasi-hapus');

    return Map<String, dynamic>.from(response['data'] as Map);
  }

  // Menghapus destinasi setelah persetujuan pengelola.
  Future<String> hapusDestinasi(int id) async {
    final response = await api.deleteJson(
      '$_endpoint/$id',
      data: {'konfirmasi': true},
    );

    return response['message']?.toString() ?? 'Destinasi berhasil dihapus.';
  }

  // Membuka halaman berikutnya.
  Future<void> halamanBerikutnya() async {
    final pagination = _pagination;

    if (pagination == null || !pagination.hasMorePages) {
      return;
    }

    await loadDestinasi(page: pagination.currentPage + 1);
  }

  // Membuka halaman sebelumnya.
  Future<void> halamanSebelumnya() async {
    final pagination = _pagination;

    if (pagination == null || pagination.currentPage <= 1) {
      return;
    }

    await loadDestinasi(page: pagination.currentPage - 1);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
