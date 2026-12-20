import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/ulasan_wisata_model.dart';
import '../services/api_service.dart';

class UlasanWisataProvider extends ChangeNotifier {
  final ApiService api;

  UlasanWisataProvider(this.api);

  static const String _endpoint = '/ulasan-wisata';

  PengelolaanUlasanModel? _pengelolaan;

  bool _loading = false;
  bool _disposed = false;

  String? _error;

  PengelolaanUlasanModel? get pengelolaan => _pengelolaan;

  bool get loading => _loading;

  String? get error => _error;

  // ==================================================
  // MENGAMBIL PENGELOLAAN ULASAN
  // ==================================================

  Future<void> loadPengelolaan(int idPemesanan) async {
    if (_loading || _disposed) return;

    if (_pengelolaan?.pemesanan.id != idPemesanan) {
      _pengelolaan = null;
    }

    _loading = true;
    _error = null;

    notifyListeners();

    try {
      final response = await api.getJson('$_endpoint/pemesanan/$idPemesanan');

      if (_disposed) return;

      _pengelolaan = PengelolaanUlasanModel.fromJson(response);
    } on ApiException catch (e) {
      if (_disposed) return;

      _error = e.message;
    } catch (_) {
      if (_disposed) return;

      _error = 'Data pengelolaan ulasan gagal dimuat.';
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // ==================================================
  // MENYIAPKAN FORMULIR DAN MEDIA
  // ==================================================

  Future<FormData> _buatFormData({
    required int rating,
    required String teksUlasan,
    List<PlatformFile> foto = const [],
    PlatformFile? video,
    List<int> hapusMedia = const [],
  }) async {
    final teks = teksUlasan.trim();

    if (rating < 1 || rating > 5) {
      throw const ApiException('Rating harus antara 1 sampai 5 bintang.');
    }

    if (teks.runes.length < 10 || teks.runes.length > 1000) {
      throw const ApiException(
        'Teks ulasan harus berisi 10 sampai 1.000 karakter.',
      );
    }

    if (foto.length > 5) {
      throw const ApiException('Maksimal mengunggah 5 foto.');
    }

    final form = FormData();

    form.fields.addAll([
      MapEntry('rating', rating.toString()),
      MapEntry('teks_ulasan', teks),
    ]);

    // ID media lama yang akan dihapus.
    for (final id in hapusMedia) {
      form.fields.add(MapEntry('hapus_media[]', id.toString()));
    }

    // Foto baru.
    for (final file in foto) {
      final ekstensi = file.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png'].contains(ekstensi)) {
        throw const ApiException('Format foto harus JPG, JPEG, atau PNG.');
      }

      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        throw const ApiException('Berkas foto tidak boleh kosong.');
      }

      if (bytes.length > 2 * 1024 * 1024) {
        throw const ApiException('Ukuran setiap foto maksimal 2 MB.');
      }

      form.files.add(
        MapEntry('foto[]', MultipartFile.fromBytes(bytes, filename: file.name)),
      );
    }

    // Video baru.
    if (video != null) {
      final ekstensi = video.name.split('.').last.toLowerCase();

      if (ekstensi != 'mp4') {
        throw const ApiException('Format video harus MP4.');
      }

      final bytes = await video.readAsBytes();

      if (bytes.isEmpty) {
        throw const ApiException('Berkas video tidak boleh kosong.');
      }

      if (bytes.length > 20 * 1024 * 1024) {
        throw const ApiException('Ukuran video maksimal 20 MB.');
      }

      form.files.add(
        MapEntry('video', MultipartFile.fromBytes(bytes, filename: video.name)),
      );
    }

    return form;
  }

  // ==================================================
  // TAMBAH ULASAN WISATA
  // ==================================================

  Future<int> tambahUlasan({
    required int idPemesanan,
    required int rating,
    required String teksUlasan,
    List<PlatformFile> foto = const [],
    PlatformFile? video,
  }) async {
    final formData = await _buatFormData(
      rating: rating,
      teksUlasan: teksUlasan,
      foto: foto,
      video: video,
    );

    final response = await api.postMultipart(
      '$_endpoint/pemesanan/$idPemesanan',
      data: formData,
    );

    final id = int.tryParse(response['id_ulasan']?.toString() ?? '');

    if (id == null) {
      throw const ApiException(
        'ID ulasan tidak ditemukan pada respons server.',
      );
    }

    return id;
  }

  // ==================================================
  // DETAIL ULASAN WISATA
  // ==================================================

  Future<DetailUlasanModel> ambilDetail(int idUlasan) async {
    final response = await api.getJson('$_endpoint/$idUlasan');

    return DetailUlasanModel.fromJson(response);
  }

  // ==================================================
  // UBAH ULASAN WISATA
  // ==================================================

  Future<String> ubahUlasan({
    required int idUlasan,
    required int rating,
    required String teksUlasan,
    List<PlatformFile> foto = const [],
    PlatformFile? video,
    List<int> hapusMedia = const [],
  }) async {
    final formData = await _buatFormData(
      rating: rating,
      teksUlasan: teksUlasan,
      foto: foto,
      video: video,
      hapusMedia: hapusMedia,
    );

    final response = await api.postMultipart(
      '$_endpoint/$idUlasan/ubah',
      data: formData,
    );

    return response['message']?.toString() ??
        'Ulasan wisata berhasil diperbarui.';
  }

  // ==================================================
  // HISTORI ULASAN
  // ==================================================

  Future<DetailUlasanModel> ambilHistori(int idUlasan) async {
    final response = await api.getJson('$_endpoint/$idUlasan/histori');

    return DetailUlasanModel.fromJson(response);
  }

  // ==================================================
  // KONFIRMASI PENGHAPUSAN
  // ==================================================

  Future<KonfirmasiHapusUlasanModel> konfirmasiHapus(
    String jenis,
    int id,
  ) async {
    if (!['ulasan', 'pesan'].contains(jenis)) {
      throw const ApiException('Jenis penghapusan tidak valid.');
    }

    final response = await api.getJson(
      '$_endpoint/konfirmasi-hapus/$jenis/$id',
    );

    return KonfirmasiHapusUlasanModel.fromJson(response);
  }

  // ==================================================
  // HAPUS ULASAN
  // ==================================================

  Future<String> hapusUlasan(int idUlasan) async {
    final response = await api.deleteJson('$_endpoint/$idUlasan');

    return response['message']?.toString() ?? 'Ulasan wisata berhasil dihapus.';
  }

  // ==================================================
  // VALIDASI BALASAN WISATAWAN
  // ==================================================

  String _validasiBalasan(String teksPesan) {
    final teks = teksPesan.trim();

    if (teks.isEmpty || teks.runes.length > 1000) {
      throw const ApiException('Balasan harus berisi 1 sampai 1.000 karakter.');
    }

    return teks;
  }

  // ==================================================
  // TAMBAH BALASAN WISATAWAN
  // ==================================================

  Future<String> tambahBalasan({
    required int idUlasan,
    required String teksPesan,
  }) async {
    final response = await api.postJson(
      '$_endpoint/$idUlasan/balasan',
      data: {'teks_pesan': _validasiBalasan(teksPesan)},
    );

    return response['message']?.toString() ?? 'Balasan berhasil ditambahkan.';
  }

  // ==================================================
  // UBAH BALASAN WISATAWAN
  // ==================================================

  Future<String> ubahBalasan({
    required int idPesan,
    required String teksPesan,
  }) async {
    final response = await api.putJson(
      '$_endpoint/balasan/$idPesan',
      data: {'teks_pesan': _validasiBalasan(teksPesan)},
    );

    return response['message']?.toString() ?? 'Balasan berhasil diperbarui.';
  }

  // ==================================================
  // HAPUS BALASAN WISATAWAN
  // ==================================================

  Future<String> hapusBalasan(int idPesan) async {
    final response = await api.deleteJson('$_endpoint/balasan/$idPesan');

    return response['message']?.toString() ?? 'Balasan berhasil dihapus.';
  }

  // ==================================================
  // ULASAN PUBLIK DESTINASI
  // ==================================================

  Future<UlasanPublikModel> ambilUlasanPublik(
    int idDestinasi, {
    int page = 1,
  }) async {
    final response = await api.getJson(
      '/destinasi/$idDestinasi/ulasan',
      queryParameters: {'page': page},
    );

    return UlasanPublikModel.fromJson(response);
  }

  // ==================================================
  // MEDIA ULASAN
  // ==================================================

  String _pathMedia(int idMedia, {bool publik = false}) {
    if (publik) {
      return '$_endpoint/media-publik/$idMedia';
    }

    return '$_endpoint/media/$idMedia';
  }

  Future<Uint8List> ambilFoto(int idMedia, {bool publik = false}) {
    return api.getImageBytes(_pathMedia(idMedia, publik: publik));
  }

  Future<({Uint8List bytes, String mimeType})> ambilVideo(
    int idMedia, {
    bool publik = false,
  }) {
    return api.getVideoBytes(_pathMedia(idMedia, publik: publik));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
