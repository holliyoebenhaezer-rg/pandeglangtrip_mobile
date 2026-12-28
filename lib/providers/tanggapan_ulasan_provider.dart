import 'dart:typed_data';

import '../services/api_service.dart';
import '../models/tanggapan_ulasan_model.dart';

class TanggapanUlasanProvider {
  final ApiService api;

  TanggapanUlasanProvider(this.api);

  static const String _path = '/pengelola/tanggapan-ulasan';

  // ==================================================
  // DAFTAR ULASAN DAN FILTER
  // ==================================================

  Future<DaftarTanggapanModel> ambilDaftar({
    String kataKunci = '',
    int? idDestinasi,
    int? rating,
    String sentimen = '',
    String statusTanggapan = '',
    int page = 1,
  }) async {
    final response = await api.getJson(
      _path,

      queryParameters: {
        'page': page,

        if (kataKunci.trim().isNotEmpty) 'kata_kunci': kataKunci.trim(),

        'id_tiket_destinasi': ?idDestinasi,

        'rating': ?rating,

        if (sentimen.isNotEmpty) 'sentimen': sentimen,

        if (statusTanggapan.isNotEmpty) 'status_tanggapan': statusTanggapan,
      },
    );

    return DaftarTanggapanModel.fromJson(response);
  }

  // ==================================================
  // DETAIL ULASAN DAN PERCAKAPAN
  // ==================================================

  Future<DetailTanggapanModel> ambilDetail(
    int idUlasan, {
    bool histori = false,
  }) async {
    final response = await api.getJson(
      histori ? '$_path/histori/$idUlasan' : '$_path/$idUlasan',
    );

    return DetailTanggapanModel.fromJson(response);
  }

  // ==================================================
  // HISTORI ULASAN
  // ==================================================

  Future<HistoriTanggapanModel> ambilHistori({int page = 1}) async {
    final response = await api.getJson(
      '$_path/histori',

      queryParameters: {'page': page},
    );

    return HistoriTanggapanModel.fromJson(response);
  }

  // ==================================================
  // TANGGAPAN PERTAMA
  // ==================================================

  Future<String> tambahTanggapan({
    required int idUlasan,
    required String teksPesan,
  }) async {
    final response = await api.postJson(
      '$_path/$idUlasan/tanggapan',

      data: {'teks_pesan': teksPesan.trim()},
    );

    return response['message']?.toString() ?? 'Tanggapan berhasil dikirim.';
  }

  // ==================================================
  // BALASAN LANJUTAN
  // ==================================================

  Future<String> tambahBalasan({
    required int idUlasan,
    required int idPesanInduk,
    required String teksPesan,
  }) async {
    final response = await api.postJson(
      '$_path/$idUlasan/balasan',

      data: {'id_pesan_induk': idPesanInduk, 'teks_pesan': teksPesan.trim()},
    );

    return response['message']?.toString() ?? 'Balasan berhasil dikirim.';
  }

  // ==================================================
  // UBAH TANGGAPAN ATAU BALASAN
  // ==================================================

  Future<String> ubahTanggapan({
    required int idPesan,
    required String teksPesan,
  }) async {
    final response = await api.putJson(
      '$_path/pesan/$idPesan',

      data: {'teks_pesan': teksPesan.trim()},
    );

    return response['message']?.toString() ?? 'Tanggapan berhasil diperbarui.';
  }

  // ==================================================
  // KONFIRMASI PENGHAPUSAN
  // ==================================================

  Future<KonfirmasiHapusTanggapanModel> konfirmasiHapus(int idPesan) async {
    final response = await api.getJson(
      '$_path/pesan/$idPesan/konfirmasi-hapus',
    );

    return KonfirmasiHapusTanggapanModel.fromJson(response);
  }

  // ==================================================
  // HAPUS TANGGAPAN ATAU BALASAN
  // ==================================================

  Future<String> hapusTanggapan(int idPesan) async {
    final response = await api.deleteJson(
      '$_path/pesan/$idPesan',

      data: {'konfirmasi': true},
    );

    return response['message']?.toString() ?? 'Tanggapan berhasil dihapus.';
  }

  // ==================================================
  // MEDIA ULASAN
  // ==================================================

  Future<Uint8List> ambilFoto(int idMedia) {
    return api.getImageBytes('$_path/media/$idMedia');
  }

  Future<({Uint8List bytes, String mimeType})> ambilVideo(int idMedia) {
    return api.getVideoBytes('$_path/media/$idMedia');
  }
}
