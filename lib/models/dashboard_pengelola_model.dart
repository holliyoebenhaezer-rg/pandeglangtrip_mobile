class DashboardPengelolaModel {
  final double pendapatan;
  final int tiketTerjual;
  final int destinasiAktif;
  final int totalPemesanan;
  final int totalDestinasi;
  final int draft;
  final int nonaktif;

  final List<PenjualanHarian> grafikPenjualan;

  final int totalJadwal;
  final int totalKuota;
  final int sisaKuota;

  final int totalUlasan;
  final double rataRataRating;

  const DashboardPengelolaModel({
    required this.pendapatan,
    required this.tiketTerjual,
    required this.destinasiAktif,
    required this.totalPemesanan,
    required this.totalDestinasi,
    required this.draft,
    required this.nonaktif,
    required this.grafikPenjualan,
    required this.totalJadwal,
    required this.totalKuota,
    required this.sisaKuota,
    required this.totalUlasan,
    required this.rataRataRating,
  });

  factory DashboardPengelolaModel.fromJson(Map<String, dynamic> json) {
    final statistik = Map<String, dynamic>.from(json['statistik'] as Map);

    final jadwal = Map<String, dynamic>.from(json['ringkasan_jadwal'] as Map);

    final ulasan = Map<String, dynamic>.from(json['ringkasan_ulasan'] as Map);

    final grafik = json['grafik_penjualan'] as List;

    return DashboardPengelolaModel(
      pendapatan: bacaAngka(statistik['pendapatan']).toDouble(),

      tiketTerjual: bacaAngka(statistik['tiket_terjual']).toInt(),

      destinasiAktif: bacaAngka(statistik['destinasi_aktif']).toInt(),

      totalPemesanan: bacaAngka(statistik['total_pemesanan']).toInt(),

      totalDestinasi: bacaAngka(statistik['total_destinasi']).toInt(),

      draft: bacaAngka(statistik['draft']).toInt(),

      nonaktif: bacaAngka(statistik['nonaktif']).toInt(),

      grafikPenjualan: List.unmodifiable(
        grafik.map(
          (item) =>
              PenjualanHarian.fromJson(Map<String, dynamic>.from(item as Map)),
        ),
      ),

      totalJadwal: bacaAngka(jadwal['total_jadwal']).toInt(),

      totalKuota: bacaAngka(jadwal['total_kuota']).toInt(),

      sisaKuota: bacaAngka(jadwal['sisa_kuota']).toInt(),

      totalUlasan: bacaAngka(ulasan['total_ulasan']).toInt(),

      rataRataRating: bacaAngka(ulasan['rata_rata_rating']).toDouble(),
    );
  }

  static num bacaAngka(dynamic value) {
    if (value is num && value.isFinite) {
      return value;
    }

    if (value is String) {
      final hasil = num.tryParse(value);

      if (hasil != null && hasil.isFinite) {
        return hasil;
      }
    }

    throw FormatException('Format angka dashboard tidak valid: $value');
  }
}

class PenjualanHarian {
  final String label;
  final int jumlah;

  const PenjualanHarian({required this.label, required this.jumlah});

  factory PenjualanHarian.fromJson(Map<String, dynamic> json) {
    return PenjualanHarian(
      label: json['label'] as String,
      jumlah: DashboardPengelolaModel.bacaAngka(json['jumlah']).toInt(),
    );
  }
}
