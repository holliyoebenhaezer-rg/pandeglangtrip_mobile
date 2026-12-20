// Model destinasi untuk pengelolaan jadwal tiket.
class JadwalDestinasiModel {
  final int id;
  final String name;
  final String? kategori;
  final String? location;
  final String statusPublikasi;
  final bool hasFoto;
  final int jumlahJadwal;

  const JadwalDestinasiModel({
    required this.id,
    required this.name,
    this.kategori,
    this.location,
    required this.statusPublikasi,
    required this.hasFoto,
    required this.jumlahJadwal,
  });

  factory JadwalDestinasiModel.fromJson(Map<String, dynamic> json) {
    return JadwalDestinasiModel(
      id: (json['id'] as num).toInt(),
      name: json['name'].toString(),
      kategori: json['kategori']?.toString(),
      location: json['location']?.toString(),
      statusPublikasi: json['status_publikasi'].toString(),
      hasFoto: json['has_foto'] == true,
      jumlahJadwal: (json['jumlah_jadwal'] as num).toInt(),
    );
  }
}

// Model jadwal operasional per hari.
class JadwalTiketModel {
  final int idJadwal;
  final int idTiketDestinasi;
  final String hariOperasional;
  final String? tanggalMulai;
  final String? tanggalBerakhir;
  final String jamBuka;
  final String jamTutup;
  final int kuotaTiket;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const JadwalTiketModel({
    required this.idJadwal,
    required this.idTiketDestinasi,
    required this.hariOperasional,
    this.tanggalMulai,
    this.tanggalBerakhir,
    required this.jamBuka,
    required this.jamTutup,
    required this.kuotaTiket,
    this.createdAt,
    this.updatedAt,
  });

  bool get isJadwalLama => tanggalMulai == null || tanggalBerakhir == null;

  factory JadwalTiketModel.fromJson(Map<String, dynamic> json) {
    return JadwalTiketModel(
      idJadwal: (json['id_jadwal'] as num).toInt(),

      idTiketDestinasi: (json['id_tiket_destinasi'] as num).toInt(),

      hariOperasional: json['hari_operasional'].toString(),

      tanggalMulai: json['tanggal_mulai']?.toString(),

      tanggalBerakhir: json['tanggal_berakhir']?.toString(),

      jamBuka: json['jam_buka'].toString(),

      jamTutup: json['jam_tutup'].toString(),

      kuotaTiket: (json['kuota_tiket'] as num).toInt(),

      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),

      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
    );
  }
}

// Model pengelompokan jadwal berdasarkan periode.
class PeriodeJadwalModel {
  final String periode;
  final String? tanggalMulai;
  final String? tanggalBerakhir;
  final int totalJadwal;
  final int totalKuota;
  final List<JadwalTiketModel> jadwal;

  const PeriodeJadwalModel({
    required this.periode,
    this.tanggalMulai,
    this.tanggalBerakhir,
    required this.totalJadwal,
    required this.totalKuota,
    required this.jadwal,
  });

  bool get isJadwalLama => tanggalMulai == null || tanggalBerakhir == null;

  factory PeriodeJadwalModel.fromJson(Map<String, dynamic> json) {
    return PeriodeJadwalModel(
      periode: json['periode'].toString(),

      tanggalMulai: json['tanggal_mulai']?.toString(),

      tanggalBerakhir: json['tanggal_berakhir']?.toString(),

      totalJadwal: (json['total_jadwal'] as num).toInt(),

      totalKuota: (json['total_kuota'] as num).toInt(),

      jadwal: (json['jadwal'] as List)
          .map(
            (item) => JadwalTiketModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

// Statistik seluruh periode jadwal.
class StatistikJadwalModel {
  final int totalPeriode;
  final int totalJadwal;
  final int totalKuota;

  const StatistikJadwalModel({
    required this.totalPeriode,
    required this.totalJadwal,
    required this.totalKuota,
  });

  factory StatistikJadwalModel.fromJson(Map<String, dynamic> json) {
    return StatistikJadwalModel(
      totalPeriode: (json['total_periode'] as num).toInt(),
      totalJadwal: (json['total_jadwal'] as num).toInt(),
      totalKuota: (json['total_kuota'] as num).toInt(),
    );
  }
}

// Respons daftar jadwal dari Laravel.
class DaftarJadwalModel {
  final JadwalDestinasiModel destinasi;
  final String hariIni;
  final DateTime waktuSekarang;
  final List<String> hariOperasional;
  final StatistikJadwalModel statistik;
  final List<PeriodeJadwalModel> daftarPeriode;

  const DaftarJadwalModel({
    required this.destinasi,
    required this.hariIni,
    required this.waktuSekarang,
    required this.hariOperasional,
    required this.statistik,
    required this.daftarPeriode,
  });

  factory DaftarJadwalModel.fromJson(Map<String, dynamic> json) {
    return DaftarJadwalModel(
      destinasi: JadwalDestinasiModel.fromJson(
        Map<String, dynamic>.from(json['destinasi'] as Map),
      ),

      hariIni: json['hari_ini'].toString(),

      waktuSekarang: DateTime.parse(json['waktu_sekarang'].toString()),

      hariOperasional: List<String>.from(json['hari_operasional'] as List),

      statistik: StatistikJadwalModel.fromJson(
        Map<String, dynamic>.from(json['statistik'] as Map),
      ),

      daftarPeriode: (json['data'] as List)
          .map(
            (item) => PeriodeJadwalModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

// Informasi dampak penghapusan jadwal.
class KonfirmasiHapusJadwalModel {
  final JadwalTiketModel jadwal;
  final bool memilikiRiwayat;
  final int jumlahJadwalLain;
  final String metodePenghapusan;

  const KonfirmasiHapusJadwalModel({
    required this.jadwal,
    required this.memilikiRiwayat,
    required this.jumlahJadwalLain,
    required this.metodePenghapusan,
  });

  factory KonfirmasiHapusJadwalModel.fromJson(Map<String, dynamic> json) {
    final dampak = Map<String, dynamic>.from(json['informasi_dampak'] as Map);

    return KonfirmasiHapusJadwalModel(
      jadwal: JadwalTiketModel.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      ),

      memilikiRiwayat: dampak['memiliki_riwayat'] == true,

      jumlahJadwalLain: (dampak['jumlah_jadwal_lain'] as num).toInt(),

      metodePenghapusan: dampak['metode_penghapusan'].toString(),
    );
  }
}
