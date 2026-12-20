import 'package:flutter/material.dart';

import 'package:pandeglangtrip_mobile/models/jadwal_tiket_model.dart';
import 'package:pandeglangtrip_mobile/providers/jadwal_tiket_provider.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/jadwal_tiket_form_page.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/jadwal_tiket_detail_page.dart';

class JadwalTiketPeriodePage extends StatefulWidget {
  final int idDestinasi;
  final JadwalTiketProvider provider;

  const JadwalTiketPeriodePage({
    super.key,
    required this.idDestinasi,
    required this.provider,
  });

  @override
  State<JadwalTiketPeriodePage> createState() => _JadwalTiketPeriodePageState();
}

class _JadwalTiketPeriodePageState extends State<JadwalTiketPeriodePage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  late Future<DaftarJadwalModel> _future;

  bool _menghapus = false;

  @override
  void initState() {
    super.initState();

    _future = widget.provider.ambilDaftarJadwal(widget.idDestinasi);
  }

  Future<void> _refresh() async {
    final future = widget.provider.ambilDaftarJadwal(widget.idDestinasi);

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  String _tanggal(String? value) {
    if (value == null) return '—';

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _tanggalApi(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _angka(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
  }

  BoxDecoration _panel() {
    return BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(20),

      border: Border.all(color: const Color(0xFFE0E8E1)),

      boxShadow: const [
        BoxShadow(
          color: Color(0x10103C32),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: const Text(
          'Jadwal Operasional',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),

      body: FutureBuilder<DaftarJadwalModel>(
        future: _future,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: emerald,
                    ),

                    const SizedBox(height: 15),

                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    OutlinedButton(
                      onPressed: _refresh,
                      child: const Text('Coba Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refresh,
            color: emerald,

            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),

              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        _buildHeader(data.destinasi),

                        const SizedBox(height: 18),

                        _buildStatistik(data.statistik),

                        const SizedBox(height: 18),

                        _buildJudulPeriode(data),

                        const SizedBox(height: 12),

                        if (data.daftarPeriode.isEmpty)
                          _buildEmpty()
                        else
                          ...data.daftarPeriode.map(
                            (periode) => Padding(
                              padding: const EdgeInsets.only(bottom: 18),

                              child: _buildPeriode(periode, data),
                            ),
                          ),

                        _buildKetentuan(),

                        const SizedBox(height: 18),

                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },

                          icon: const Icon(Icons.arrow_back),

                          label: const Text('Daftar Destinasi'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(JadwalDestinasiModel destinasi) {
    return Container(
      padding: const EdgeInsets.all(23),

      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [forest, emerald]),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.calendar_month_outlined, color: gold, size: 30),

          const SizedBox(height: 13),

          Text(
            destinasi.name,

            style: const TextStyle(
              fontSize: 25,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            destinasi.location ?? 'Lokasi belum dilengkapi',

            style: const TextStyle(color: Color(0xFFD4EBE0), fontSize: 12),
          ),

          const SizedBox(height: 12),

          Text(
            destinasi.statusPublikasi,

            style: const TextStyle(color: gold, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistik(StatistikJadwalModel statistik) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final itemWidth = width >= 600 ? (width - 24) / 3 : width;

        return Wrap(
          spacing: 12,
          runSpacing: 12,

          children: [
            SizedBox(
              width: itemWidth,

              child: _statCard(
                Icons.date_range_outlined,
                'Total Periode',
                _angka(statistik.totalPeriode),
              ),
            ),

            SizedBox(
              width: itemWidth,

              child: _statCard(
                Icons.event_available_outlined,
                'Total Jadwal',
                _angka(statistik.totalJadwal),
              ),
            ),

            SizedBox(
              width: itemWidth,

              child: _statCard(
                Icons.confirmation_number_outlined,
                'Total Kuota Tiket',
                _angka(statistik.totalKuota),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _panel(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            padding: const EdgeInsets.all(9),

            decoration: BoxDecoration(
              color: sage,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: emerald),
          ),

          const SizedBox(height: 12),

          Text(label, style: const TextStyle(fontSize: 12, color: muted)),

          Text(
            value,

            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: forest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJudulPeriode(DaftarJadwalModel data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Daftar Periode Jadwal',
            style: TextStyle(
              color: forest,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Kelola jadwal kunjungan berdasarkan periode '
            'tanggal maksimal 7 hari.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: forest,
              foregroundColor: gold,
            ),
            onPressed: () => _bukaForm(data),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Jadwal'),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriode(PeriodeJadwalModel periode, DaftarJadwalModel data) {
    final mulai = DateTime.tryParse(periode.tanggalMulai ?? '');

    final akhir = DateTime.tryParse(periode.tanggalBerakhir ?? '');

    final hariIni = DateTime.parse(data.hariIni);

    final daftarBaris = <Widget>[];

    String statusPeriode = 'Jadwal Lama';

    int? hariTutup;

    if (mulai != null && akhir != null) {
      if (akhir.isBefore(hariIni)) {
        statusPeriode = 'Selesai';
      } else if (mulai.isAfter(hariIni)) {
        statusPeriode = 'Akan Datang';
      } else {
        statusPeriode = 'Berlangsung';
      }

      final durasi =
          DateTime.utc(akhir.year, akhir.month, akhir.day)
              .difference(DateTime.utc(mulai.year, mulai.month, mulai.day))
              .inDays +
          1;

      hariTutup = durasi - periode.totalJadwal;

      final jadwalPerHari = {
        for (final jadwal in periode.jadwal) jadwal.hariOperasional: jadwal,
      };

      for (int i = 0; i < durasi; i++) {
        final tanggal = DateTime(mulai.year, mulai.month, mulai.day + i);

        final hari = data.hariOperasional[tanggal.weekday - 1];

        daftarBaris.add(
          _buildHari(
            hari: hari,
            tanggal: _tanggalApi(tanggal),
            jadwal: jadwalPerHari[hari],
            waktuSekarang: data.waktuSekarang,
            data: data,
          ),
        );
      }
    } else {
      for (final jadwal in periode.jadwal) {
        daftarBaris.add(
          _buildHari(
            hari: jadwal.hariOperasional,
            tanggal: null,
            jadwal: jadwal,
            waktuSekarang: data.waktuSekarang,
            data: data,
          ),
        );
      }
    }

    return Container(
      decoration: _panel(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Container(
            padding: const EdgeInsets.all(18),

            decoration: const BoxDecoration(
              color: Color(0xFFF0F5F0),

              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'PERIODE JADWAL',

                  style: TextStyle(
                    color: darkGold,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  periode.isJadwalLama
                      ? 'Jadwal Lama'
                      : '${_tanggal(periode.tanggalMulai)}'
                            ' – '
                            '${_tanggal(periode.tanggalBerakhir)}',

                  style: const TextStyle(
                    color: forest,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 10),

                _badge(statusPeriode, emerald),

                const SizedBox(height: 15),

                Wrap(
                  spacing: 22,
                  runSpacing: 12,

                  children: [
                    _ringkasan('Hari Operasional', '${periode.totalJadwal}'),

                    _ringkasan(
                      'Hari Tanpa Jadwal',
                      hariTutup == null ? '—' : '$hariTutup',
                    ),

                    _ringkasan('Kuota Tiket', _angka(periode.totalKuota)),
                  ],
                ),
              ],
            ),
          ),

          ...daftarBaris,

          Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Total Kapasitas Periode',
                  style: TextStyle(fontSize: 12, color: muted),
                ),

                const SizedBox(height: 5),

                Text(
                  '${_angka(periode.totalKuota)} tiket',

                  style: const TextStyle(
                    color: forest,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Kapasitas awal, bukan sisa kuota aktual.',

                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasan(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),

        const SizedBox(height: 5),

        Text(
          value,

          style: const TextStyle(
            color: forest,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        text,

        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildHari({
    required String hari,
    required String? tanggal,
    required JadwalTiketModel? jadwal,
    required DateTime waktuSekarang,
    required DaftarJadwalModel data,
  }) {
    bool selesai = false;

    if (tanggal != null && jadwal != null) {
      final tutup = DateTime.tryParse('${tanggal}T${jadwal.jamTutup}:00+07:00');

      if (tutup != null) {
        selesai = !tutup.isAfter(waktuSekarang);
      }
    }

    final status = jadwal == null
        ? 'Belum Terjadwal'
        : selesai
        ? 'Selesai'
        : 'Terjadwal';

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE7EBE7))),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(11),
                ),

                child: Icon(
                  Icons.calendar_today_outlined,

                  color: jadwal == null ? muted : emerald,

                  size: 19,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      hari,

                      style: const TextStyle(
                        color: forest,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Text(
                      _tanggal(tanggal),

                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),

              _badge(status, jadwal == null || selesai ? muted : emerald),
            ],
          ),

          if (jadwal != null)
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                IconButton(
                  tooltip: 'Lihat Jadwal',
                  color: emerald,
                  onPressed: () => _bukaDetail(data, jadwal),
                  icon: const Icon(Icons.visibility_outlined),
                ),
                IconButton(
                  tooltip: 'Ubah Jadwal',
                  color: darkGold,
                  onPressed: () => _bukaForm(data, jadwal: jadwal),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus Jadwal',
                  color: Colors.red.shade700,
                  onPressed: _menghapus
                      ? null
                      : () => _hapusJadwal(data, jadwal),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            )
          else if (tanggal != null &&
              !DateTime.parse(tanggal).isBefore(DateTime.parse(data.hariIni)))
            TextButton.icon(
              onPressed: () => _bukaForm(data),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Jadwal'),
            ),

          if (jadwal != null) ...[
            const SizedBox(height: 13),

            Wrap(
              spacing: 20,
              runSpacing: 10,

              children: [
                Text(
                  '${jadwal.jamBuka} – '
                  '${jadwal.jamTutup} WIB',

                  style: const TextStyle(color: forest, fontSize: 13),
                ),

                Text(
                  '${_angka(jadwal.kuotaTiket)} tiket',

                  style: const TextStyle(
                    color: emerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _bukaForm(
    DaftarJadwalModel data, {
    JadwalTiketModel? jadwal,
  }) async {
    final hasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => JadwalTiketFormPage(
          provider: widget.provider,
          data: data,
          jadwal: jadwal,
        ),
      ),
    );

    if (mounted && hasil == true) {
      await _refresh();
    }
  }

  Future<void> _bukaDetail(
    DaftarJadwalModel data,
    JadwalTiketModel jadwal,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JadwalTiketDetailPage(
          provider: widget.provider,
          data: data,
          idJadwal: jadwal.idJadwal,
        ),
      ),
    );

    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _hapusJadwal(
    DaftarJadwalModel data,
    JadwalTiketModel jadwal,
  ) async {
    if (_menghapus) return;

    setState(() {
      _menghapus = true;
    });

    try {
      final berhasil = await hapusJadwalDenganKonfirmasi(
        context: context,
        provider: widget.provider,
        idDestinasi: data.destinasi.id,
        idJadwal: jadwal.idJadwal,
      );

      if (mounted && berhasil) {
        await _refresh();
      }
    } finally {
      if (mounted) {
        setState(() {
          _menghapus = false;
        });
      }
    }
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: _panel(),

      child: const Column(
        children: [
          Icon(Icons.event_busy_outlined, size: 45, color: emerald),

          SizedBox(height: 12),

          Text(
            'Belum Ada Jadwal',

            style: TextStyle(
              color: forest,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Destinasi ini belum memiliki periode '
            'jadwal operasional.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget _buildKetentuan() {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E4),

        borderRadius: BorderRadius.circular(15),

        border: Border.all(color: const Color(0xFFE4D6B0)),
      ),

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline, color: darkGold),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Ketentuan Jadwal Operasional',

                  style: TextStyle(
                    color: darkGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Setiap periode jadwal berlaku maksimal '
                  '7 hari kalender dan tidak diperpanjang '
                  'secara otomatis. Hari tanpa jadwal tidak '
                  'dapat digunakan untuk pemesanan. '
                  'Perubahan dan penghapusan jadwal akan '
                  'diperiksa berdasarkan pemesanan terkait.',

                  style: TextStyle(fontSize: 12, height: 1.6, color: forest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
