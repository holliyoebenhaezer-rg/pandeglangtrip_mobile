class TiketDestinasiModel {
  final int id;
  final String name;
  final String? kategori;
  final String? description;
  final String? location;
  final String? fasilitas;
  final String? ketentuanUmum;
  final double? price;
  final String? ketentuanTiket;

  final bool isActive;
  final String statusPublikasi;
  final bool hasFoto;
  final bool hasVideo;

  final int? schedulesCount;
  final int? bookingsCount;
  final int? reviewsCount;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TiketDestinasiModel({
    required this.id,
    required this.name,
    this.kategori,
    this.description,
    this.location,
    this.fasilitas,
    this.ketentuanUmum,
    this.price,
    this.ketentuanTiket,
    required this.isActive,
    required this.statusPublikasi,
    required this.hasFoto,
    required this.hasVideo,
    this.schedulesCount,
    this.bookingsCount,
    this.reviewsCount,
    this.createdAt,
    this.updatedAt,
  });

  bool get isDraft => statusPublikasi == 'Draft';

  bool get isPublished => statusPublikasi == 'Dipublikasikan';

  bool get isNonaktif => statusPublikasi == 'Nonaktif';

  String get hargaRupiah {
    if (price == null) {
      return 'Belum ditentukan';
    }

    final angka = price!.toStringAsFixed(2).split('.');

    final rupiah = angka[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );

    return angka[1] == '00' ? 'Rp $rupiah' : 'Rp $rupiah,${angka[1]}';
  }

  factory TiketDestinasiModel.fromJson(Map<String, dynamic> json) {
    return TiketDestinasiModel(
      id: (json['id'] as num).toInt(),

      name: json['name'] as String,

      kategori: json['kategori']?.toString(),

      description: json['description']?.toString(),

      location: json['location']?.toString(),

      fasilitas: json['fasilitas']?.toString(),

      ketentuanUmum: json['ketentuan_umum']?.toString(),

      price: json['price'] == null
          ? null
          : double.parse(json['price'].toString()),

      ketentuanTiket: json['ketentuan_tiket']?.toString(),

      isActive: json['is_active'] as bool,

      statusPublikasi: json['status_publikasi'] as String,

      hasFoto: json['has_foto'] as bool,

      hasVideo: json['has_video'] as bool,

      schedulesCount: (json['schedules_count'] as num?)?.toInt(),

      bookingsCount: (json['bookings_count'] as num?)?.toInt(),

      reviewsCount: (json['reviews_count'] as num?)?.toInt(),

      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),

      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
    );
  }
}

class StatistikTiketDestinasi {
  final int total;
  final int draft;
  final int dipublikasikan;
  final int nonaktif;

  const StatistikTiketDestinasi({
    required this.total,
    required this.draft,
    required this.dipublikasikan,
    required this.nonaktif,
  });

  factory StatistikTiketDestinasi.fromJson(Map<String, dynamic> json) {
    return StatistikTiketDestinasi(
      total: (json['total'] as num).toInt(),
      draft: (json['draft'] as num).toInt(),
      dipublikasikan: (json['dipublikasikan'] as num).toInt(),
      nonaktif: (json['nonaktif'] as num).toInt(),
    );
  }
}

class PaginationTiketDestinasi {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  const PaginationTiketDestinasi({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });

  factory PaginationTiketDestinasi.fromJson(Map<String, dynamic> json) {
    return PaginationTiketDestinasi(
      currentPage: (json['current_page'] as num).toInt(),

      lastPage: (json['last_page'] as num).toInt(),

      perPage: (json['per_page'] as num).toInt(),

      total: (json['total'] as num).toInt(),

      hasMorePages: json['has_more_pages'] as bool,
    );
  }
}