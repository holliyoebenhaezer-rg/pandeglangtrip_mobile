import 'ulasan_wisata_model.dart';

class DestinasiTanggapanModel {
  final int id;
  final String name;
  final String? kategori;
  final String? location;
  final String? statusPublikasi;
  final bool isDeleted;

  const DestinasiTanggapanModel({
    required this.id,
    required this.name,
    this.kategori,
    this.location,
    this.statusPublikasi,
    required this.isDeleted,
  });

  factory DestinasiTanggapanModel.fromJson(Map<String, dynamic> json) {
    return DestinasiTanggapanModel(
      id: (json['id'] as num).toInt(),
      name: json['name'].toString(),
      kategori: json['kategori']?.toString(),
      location: json['location']?.toString(),
      statusPublikasi: json['status_publikasi']?.toString(),
      isDeleted: json['is_deleted'] == true,
    );
  }
}

class StatistikTanggapanModel {
  final int totalUlasan;
  final double rataRataRating;

  final int rating1;
  final int rating2;
  final int rating3;
  final int rating4;
  final int rating5;

  final int positif;
  final int netral;
  final int negatif;
  final int belumDianalisis;

  final int sudahDitanggapi;
  final int belumDitanggapi;

  const StatistikTanggapanModel({
    required this.totalUlasan,
    required this.rataRataRating,
    required this.rating1,
    required this.rating2,
    required this.rating3,
    required this.rating4,
    required this.rating5,
    required this.positif,
    required this.netral,
    required this.negatif,
    required this.belumDianalisis,
    required this.sudahDitanggapi,
    required this.belumDitanggapi,
  });

  factory StatistikTanggapanModel.fromJson(Map<String, dynamic> json) {
    int angka(String key) => (json[key] as num?)?.toInt() ?? 0;

    return StatistikTanggapanModel(
      totalUlasan: angka('total_ulasan'),

      rataRataRating: (json['rata_rata_rating'] as num?)?.toDouble() ?? 0,

      rating1: angka('rating_1'),
      rating2: angka('rating_2'),
      rating3: angka('rating_3'),
      rating4: angka('rating_4'),
      rating5: angka('rating_5'),

      positif: angka('positif'),
      netral: angka('netral'),
      negatif: angka('negatif'),

      belumDianalisis: angka('belum_dianalisis'),

      sudahDitanggapi: angka('sudah_ditanggapi'),

      belumDitanggapi: angka('belum_ditanggapi'),
    );
  }
}

class TanggapanUlasanModel {
  final int idUlasan;
  final int idPemesanan;
  final String namaWisatawan;
  final String? bookingCode;

  final int idTiketDestinasi;
  final String namaDestinasi;

  final int rating;
  final String? teksUlasan;
  final String? sentimen;

  final int jumlahFoto;
  final int jumlahVideo;
  final int? jumlahTanggapan;

  final String? statusTanggapan;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  final bool isDeleted;

  const TanggapanUlasanModel({
    required this.idUlasan,
    required this.idPemesanan,
    required this.namaWisatawan,
    this.bookingCode,
    required this.idTiketDestinasi,
    required this.namaDestinasi,
    required this.rating,
    this.teksUlasan,
    this.sentimen,
    required this.jumlahFoto,
    required this.jumlahVideo,
    this.jumlahTanggapan,
    this.statusTanggapan,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    required this.isDeleted,
  });

  bool get sudahDitanggapi => statusTanggapan == 'sudah_ditanggapi';

  bool get telahDiedit =>
      createdAt != null && updatedAt != null && updatedAt!.isAfter(createdAt!);

  String get labelSentimen {
    switch (sentimen?.toLowerCase()) {
      case 'positif':
        return 'Positif';
      case 'netral':
        return 'Netral';
      case 'negatif':
        return 'Negatif';
      default:
        return 'Belum Dianalisis';
    }
  }

  String get labelStatusTanggapan {
    if (statusTanggapan == null) {
      return 'Tidak tersedia';
    }

    return sudahDitanggapi ? 'Sudah Ditanggapi' : 'Belum Ditanggapi';
  }

  factory TanggapanUlasanModel.fromJson(Map<String, dynamic> json) {
    return TanggapanUlasanModel(
      idUlasan: (json['id_ulasan'] as num).toInt(),

      idPemesanan: (json['id_pemesanan'] as num).toInt(),

      namaWisatawan: json['nama_wisatawan']?.toString() ?? 'Wisatawan',

      bookingCode: json['booking_code']?.toString(),

      idTiketDestinasi: (json['id_tiket_destinasi'] as num).toInt(),

      namaDestinasi: json['nama_destinasi']?.toString() ?? 'Destinasi',

      rating: (json['rating'] as num).toInt(),

      teksUlasan: json['teks_ulasan']?.toString(),

      sentimen: json['sentimen']?.toString(),

      jumlahFoto: (json['jumlah_foto'] as num?)?.toInt() ?? 0,

      jumlahVideo: (json['jumlah_video'] as num?)?.toInt() ?? 0,

      jumlahTanggapan: (json['jumlah_tanggapan'] as num?)?.toInt(),

      statusTanggapan: json['status_tanggapan']?.toString(),

      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),

      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),

      deletedAt: DateTime.tryParse(json['deleted_at']?.toString() ?? ''),

      isDeleted: json['is_deleted'] == true,
    );
  }
}

class PaginationTanggapanModel {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  const PaginationTanggapanModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });

  factory PaginationTanggapanModel.fromJson(Map<String, dynamic> json) {
    return PaginationTanggapanModel(
      currentPage: (json['current_page'] as num).toInt(),

      lastPage: (json['last_page'] as num).toInt(),

      perPage: (json['per_page'] as num).toInt(),

      total: (json['total'] as num).toInt(),

      hasMorePages: json['has_more_pages'] == true,
    );
  }
}

class DaftarTanggapanModel {
  final StatistikTanggapanModel statistik;
  final int jumlahHistori;

  final List<DestinasiTanggapanModel> daftarDestinasi;
  final List<TanggapanUlasanModel> data;

  final PaginationTanggapanModel pagination;

  const DaftarTanggapanModel({
    required this.statistik,
    required this.jumlahHistori,
    required this.daftarDestinasi,
    required this.data,
    required this.pagination,
  });

  factory DaftarTanggapanModel.fromJson(Map<String, dynamic> json) {
    return DaftarTanggapanModel(
      statistik: StatistikTanggapanModel.fromJson(
        Map<String, dynamic>.from(json['statistik'] as Map),
      ),

      jumlahHistori: (json['jumlah_histori'] as num?)?.toInt() ?? 0,

      daftarDestinasi: (json['daftar_destinasi'] as List)
          .map(
            (item) => DestinasiTanggapanModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      data: (json['data'] as List)
          .map(
            (item) => TanggapanUlasanModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      pagination: PaginationTanggapanModel.fromJson(
        Map<String, dynamic>.from(json['pagination'] as Map),
      ),
    );
  }
}

class DetailTanggapanModel {
  final TanggapanUlasanModel ulasan;
  final DestinasiTanggapanModel destinasi;

  final List<MediaUlasanModel> media;
  final List<PercakapanUlasanModel> percakapan;

  final bool adaTanggapanPengelola;
  final bool hanyaBaca;

  const DetailTanggapanModel({
    required this.ulasan,
    required this.destinasi,
    required this.media,
    required this.percakapan,
    required this.adaTanggapanPengelola,
    required this.hanyaBaca,
  });

  factory DetailTanggapanModel.fromJson(Map<String, dynamic> json) {
    return DetailTanggapanModel(
      ulasan: TanggapanUlasanModel.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      ),

      destinasi: DestinasiTanggapanModel.fromJson(
        Map<String, dynamic>.from(json['destinasi'] as Map),
      ),

      media: parseMediaUlasan(json['media']),

      percakapan: parsePercakapanUlasan(json['percakapan']),

      adaTanggapanPengelola: json['ada_tanggapan_pengelola'] == true,

      hanyaBaca: json['hanya_baca'] == true,
    );
  }
}

class HistoriTanggapanModel {
  final List<TanggapanUlasanModel> data;
  final PaginationTanggapanModel pagination;

  const HistoriTanggapanModel({required this.data, required this.pagination});

  factory HistoriTanggapanModel.fromJson(Map<String, dynamic> json) {
    return HistoriTanggapanModel(
      data: (json['data'] as List)
          .map(
            (item) => TanggapanUlasanModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      pagination: PaginationTanggapanModel.fromJson(
        Map<String, dynamic>.from(json['pagination'] as Map),
      ),
    );
  }
}

class KonfirmasiHapusTanggapanModel {
  final TanggapanUlasanModel ulasan;
  final PercakapanUlasanModel pesan;
  final String metodePenghapusan;
  final bool memilikiBalasan;

  const KonfirmasiHapusTanggapanModel({
    required this.ulasan,
    required this.pesan,
    required this.metodePenghapusan,
    required this.memilikiBalasan,
  });

  bool get softDelete => metodePenghapusan == 'soft_delete';

  factory KonfirmasiHapusTanggapanModel.fromJson(Map<String, dynamic> json) {
    final keterkaitan = Map<String, dynamic>.from(json['keterkaitan'] as Map);

    return KonfirmasiHapusTanggapanModel(
      ulasan: TanggapanUlasanModel.fromJson(
        Map<String, dynamic>.from(json['ulasan'] as Map),
      ),

      pesan: PercakapanUlasanModel.fromJson(
        Map<String, dynamic>.from(json['pesan'] as Map),
      ),

      metodePenghapusan: json['metode_penghapusan'].toString(),

      memilikiBalasan: keterkaitan['memiliki_balasan'] == true,
    );
  }
}
