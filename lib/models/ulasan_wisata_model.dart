Map<String, dynamic> _map(dynamic value) {
  return value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
}

int _int(dynamic value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _nullableInt(dynamic value) {
  return int.tryParse(value?.toString() ?? '');
}

double _double(dynamic value) {
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

bool _bool(dynamic value) {
  return value == true || value == 1 || value == '1' || value == 'true';
}

DateTime? _date(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '');
}

List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! List) return <T>[];

  return value.whereType<Map>().map((item) {
    return fromJson(Map<String, dynamic>.from(item));
  }).toList();
}

// ==================================================
// INFORMASI PEMESANAN
// ==================================================

class PemesananUlasanModel {
  final int id;
  final String bookingCode;
  final String status;
  final int bookableId;
  final String namaDestinasi;
  final DateTime? tanggalKunjungan;

  const PemesananUlasanModel({
    required this.id,
    required this.bookingCode,
    required this.status,
    required this.bookableId,
    required this.namaDestinasi,
    this.tanggalKunjungan,
  });

  factory PemesananUlasanModel.fromJson(Map<String, dynamic> json) {
    return PemesananUlasanModel(
      id: _int(json['id']),
      bookingCode: json['booking_code']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      bookableId: _int(json['bookable_id']),
      namaDestinasi: json['nama_destinasi']?.toString() ?? '',
      tanggalKunjungan: _date(json['tanggal_kunjungan']),
    );
  }
}

// ==================================================
// MEDIA ULASAN
// ==================================================

class MediaUlasanModel {
  final int idMedia;
  final int idUlasan;
  final String jenisMedia;

  const MediaUlasanModel({
    required this.idMedia,
    required this.idUlasan,
    required this.jenisMedia,
  });

  bool get isFoto => jenisMedia == 'foto';

  bool get isVideo => jenisMedia == 'video';

  factory MediaUlasanModel.fromJson(Map<String, dynamic> json) {
    return MediaUlasanModel(
      idMedia: _int(json['id_media']),
      idUlasan: _int(json['id_ulasan']),
      jenisMedia: json['jenis_media']?.toString() ?? '',
    );
  }
}

// ==================================================
// PERCAKAPAN ULASAN
// ==================================================

class PercakapanUlasanModel {
  final int idPesan;
  final int? idPesanInduk;
  final String peran;
  final String namaPengirim;
  final String? teksPesan;
  final bool isDeleted;
  final bool milikSaya;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PercakapanUlasanModel({
    required this.idPesan,
    this.idPesanInduk,
    required this.peran,
    required this.namaPengirim,
    this.teksPesan,
    required this.isDeleted,
    required this.milikSaya,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPengelola => peran == 'pengelola';

  bool get isEdited =>
      createdAt != null && updatedAt != null && updatedAt!.isAfter(createdAt!);

  factory PercakapanUlasanModel.fromJson(Map<String, dynamic> json) {
    return PercakapanUlasanModel(
      idPesan: _int(json['id_pesan']),
      idPesanInduk: _nullableInt(json['id_pesan_induk']),
      peran: json['peran']?.toString() ?? '',
      namaPengirim: json['nama_pengirim']?.toString() ?? '',
      teksPesan: json['teks_pesan']?.toString(),
      isDeleted: _bool(json['is_deleted']),
      milikSaya: _bool(json['milik_saya']),
      createdAt: _date(json['created_at']),
      updatedAt: _date(json['updated_at']),
    );
  }
}

List<MediaUlasanModel> parseMediaUlasan(dynamic value) {
  return _list(value, MediaUlasanModel.fromJson);
}

List<PercakapanUlasanModel> parsePercakapanUlasan(dynamic value) {
  return _list(value, PercakapanUlasanModel.fromJson);
}

// ==================================================
// ULASAN WISATA
// ==================================================

class UlasanWisataModel {
  final int idUlasan;
  final int? idPemesanan;
  final String? namaWisatawan;
  final int rating;
  final String teksUlasan;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final bool isDeleted;
  final List<MediaUlasanModel> media;
  final List<PercakapanUlasanModel> percakapan;

  const UlasanWisataModel({
    required this.idUlasan,
    this.idPemesanan,
    this.namaWisatawan,
    required this.rating,
    required this.teksUlasan,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    required this.isDeleted,
    this.media = const [],
    this.percakapan = const [],
  });

  bool get isEdited =>
      createdAt != null && updatedAt != null && updatedAt!.isAfter(createdAt!);

  factory UlasanWisataModel.fromJson(Map<String, dynamic> json) {
    return UlasanWisataModel(
      idUlasan: _int(json['id_ulasan']),
      idPemesanan: _nullableInt(json['id_pemesanan']),
      namaWisatawan: json['nama_wisatawan']?.toString(),
      rating: _int(json['rating']),
      teksUlasan: json['teks_ulasan']?.toString() ?? '',
      createdAt: _date(json['created_at']),
      updatedAt: _date(json['updated_at']),
      deletedAt: _date(json['deleted_at']),
      isDeleted: _bool(json['is_deleted']) || json['deleted_at'] != null,
      media: parseMediaUlasan(json['media']),
      percakapan: parsePercakapanUlasan(json['percakapan']),
    );
  }
}

// ==================================================
// KELAYAKAN MEMBERIKAN ULASAN
// ==================================================

class KelayakanUlasanModel {
  final bool layak;
  final String alasan;

  const KelayakanUlasanModel({required this.layak, required this.alasan});

  factory KelayakanUlasanModel.fromJson(Map<String, dynamic> json) {
    return KelayakanUlasanModel(
      layak: _bool(json['layak']),
      alasan: json['alasan']?.toString() ?? '',
    );
  }
}

// ==================================================
// HALAMAN PENGELOLAAN ULASAN WISATA
// ==================================================

class PengelolaanUlasanModel {
  final PemesananUlasanModel pemesanan;
  final KelayakanUlasanModel kelayakan;
  final UlasanWisataModel? ulasanAktif;
  final List<UlasanWisataModel> historiUlasan;
  final List<MediaUlasanModel> media;
  final List<PercakapanUlasanModel> percakapan;
  final bool adaTanggapanPengelola;

  const PengelolaanUlasanModel({
    required this.pemesanan,
    required this.kelayakan,
    this.ulasanAktif,
    required this.historiUlasan,
    required this.media,
    required this.percakapan,
    required this.adaTanggapanPengelola,
  });

  factory PengelolaanUlasanModel.fromJson(Map<String, dynamic> json) {
    return PengelolaanUlasanModel(
      pemesanan: PemesananUlasanModel.fromJson(_map(json['pemesanan'])),
      kelayakan: KelayakanUlasanModel.fromJson(_map(json['kelayakan'])),
      ulasanAktif: json['ulasan_aktif'] == null
          ? null
          : UlasanWisataModel.fromJson(_map(json['ulasan_aktif'])),
      historiUlasan: _list(json['histori_ulasan'], UlasanWisataModel.fromJson),
      media: parseMediaUlasan(json['media']),
      percakapan: parsePercakapanUlasan(json['percakapan']),
      adaTanggapanPengelola: _bool(json['ada_tanggapan_pengelola']),
    );
  }
}

// ==================================================
// DETAIL DAN HISTORI ULASAN
// ==================================================

class DetailUlasanModel {
  final PemesananUlasanModel pemesanan;
  final UlasanWisataModel ulasan;
  final List<MediaUlasanModel> media;
  final List<PercakapanUlasanModel> percakapan;
  final bool hanyaBaca;
  final bool adaTanggapanPengelola;

  const DetailUlasanModel({
    required this.pemesanan,
    required this.ulasan,
    required this.media,
    required this.percakapan,
    required this.hanyaBaca,
    required this.adaTanggapanPengelola,
  });

  factory DetailUlasanModel.fromJson(Map<String, dynamic> json) {
    return DetailUlasanModel(
      pemesanan: PemesananUlasanModel.fromJson(_map(json['pemesanan'])),
      ulasan: UlasanWisataModel.fromJson(_map(json['data'])),
      media: parseMediaUlasan(json['media']),
      percakapan: parsePercakapanUlasan(json['percakapan']),
      hanyaBaca: _bool(json['hanya_baca']),
      adaTanggapanPengelola: _bool(json['ada_tanggapan_pengelola']),
    );
  }
}

// ==================================================
// KONFIRMASI PENGHAPUSAN
// ==================================================

class KonfirmasiHapusUlasanModel {
  final String jenis;
  final UlasanWisataModel ulasan;
  final PercakapanUlasanModel? pesan;
  final String metodePenghapusan;

  const KonfirmasiHapusUlasanModel({
    required this.jenis,
    required this.ulasan,
    this.pesan,
    required this.metodePenghapusan,
  });

  bool get isSoftDelete => metodePenghapusan == 'soft_delete';

  factory KonfirmasiHapusUlasanModel.fromJson(Map<String, dynamic> json) {
    return KonfirmasiHapusUlasanModel(
      jenis: json['jenis']?.toString() ?? '',
      ulasan: UlasanWisataModel.fromJson(_map(json['ulasan'])),
      pesan: json['pesan'] == null
          ? null
          : PercakapanUlasanModel.fromJson(_map(json['pesan'])),
      metodePenghapusan: json['metode_penghapusan']?.toString() ?? '',
    );
  }
}

// ==================================================
// STATISTIK RATING
// ==================================================

class StatistikRatingModel {
  final int totalUlasan;
  final double rataRataRating;
  final Map<int, int> distribusiRating;

  const StatistikRatingModel({
    required this.totalUlasan,
    required this.rataRataRating,
    required this.distribusiRating,
  });

  factory StatistikRatingModel.fromJson(Map<String, dynamic> json) {
    return StatistikRatingModel(
      totalUlasan: _int(json['total_ulasan']),
      rataRataRating: _double(json['rata_rata_rating']),
      distribusiRating: {
        1: _int(json['rating_1']),
        2: _int(json['rating_2']),
        3: _int(json['rating_3']),
        4: _int(json['rating_4']),
        5: _int(json['rating_5']),
      },
    );
  }

  double persentaseRating(int rating) {
    if (totalUlasan == 0) return 0;

    return (distribusiRating[rating] ?? 0) / totalUlasan;
  }
}

// ==================================================
// ULASAN PUBLIK DESTINASI
// ==================================================

class UlasanPublikModel {
  final int idDestinasi;
  final String namaDestinasi;
  final String? lokasi;
  final StatistikRatingModel statistik;
  final List<UlasanWisataModel> daftar;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasMorePages;

  const UlasanPublikModel({
    required this.idDestinasi,
    required this.namaDestinasi,
    this.lokasi,
    required this.statistik,
    required this.daftar,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.hasMorePages,
  });

  factory UlasanPublikModel.fromJson(Map<String, dynamic> json) {
    final destinasi = _map(json['destinasi']);
    final pagination = _map(json['pagination']);

    return UlasanPublikModel(
      idDestinasi: _int(destinasi['id']),
      namaDestinasi: destinasi['name']?.toString() ?? '',
      lokasi: destinasi['location']?.toString(),
      statistik: StatistikRatingModel.fromJson(_map(json['statistik_rating'])),
      daftar: _list(json['data'], UlasanWisataModel.fromJson),
      currentPage: _int(pagination['current_page']),
      lastPage: _int(pagination['last_page']),
      total: _int(pagination['total']),
      hasMorePages: _bool(pagination['has_more_pages']),
    );
  }
}
