import 'package:flutter/material.dart';

import 'package:pandeglangtrip_mobile/models/jadwal_tiket_model.dart';
import 'package:pandeglangtrip_mobile/providers/jadwal_tiket_provider.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/jadwal_tiket_form_page.dart';

class JadwalTiketDetailPage extends StatefulWidget {
  final JadwalTiketProvider provider;
  final DaftarJadwalModel data;
  final int idJadwal;

  const JadwalTiketDetailPage({
    super.key,
    required this.provider,
    required this.data,
    required this.idJadwal,
  });

  @override
  State<JadwalTiketDetailPage> createState() => _JadwalTiketDetailPageState();
}

class _JadwalTiketDetailPageState extends State<JadwalTiketDetailPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  late Future<JadwalTiketModel> _future;

  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    _future = _ambilDetail();
  }

  Future<JadwalTiketModel> _ambilDetail() {
    return widget.provider.ambilDetail(
      widget.data.destinasi.id,
      widget.idJadwal,
    );
  }

  String _tanggal(String? value) {
    if (value == null || value.isEmpty) return '—';

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _waktuWib(DateTime? date) {
    if (date == null) return '—';

    final wib = date.toUtc().add(const Duration(hours: 7));

    return '${_tanggal(wib.toIso8601String())} '
        '${wib.hour.toString().padLeft(2, '0')}:'
        '${wib.minute.toString().padLeft(2, '0')} WIB';
  }

  String? _tanggalKunjungan(JadwalTiketModel jadwal) {
    final mulai = DateTime.tryParse(jadwal.tanggalMulai ?? '');

    final akhir = DateTime.tryParse(jadwal.tanggalBerakhir ?? '');

    if (mulai == null || akhir == null) return null;

    for (int i = 0; i < 7; i++) {
      final tanggal = DateTime(mulai.year, mulai.month, mulai.day + i);

      if (tanggal.isAfter(akhir)) break;

      final hari = widget.data.hariOperasional[tanggal.weekday - 1];

      if (hari == jadwal.hariOperasional) {
        return '${tanggal.year}-'
            '${tanggal.month.toString().padLeft(2, '0')}-'
            '${tanggal.day.toString().padLeft(2, '0')}';
      }
    }

    return null;
  }

  String _status(JadwalTiketModel jadwal) {
    if (jadwal.isJadwalLama) return 'Jadwal Lama';

    final tanggal = _tanggalKunjungan(jadwal);

    if (tanggal == null) return 'Perlu Penyesuaian';

    final buka = DateTime.parse('${tanggal}T${jadwal.jamBuka}:00+07:00');

    final tutup = DateTime.parse('${tanggal}T${jadwal.jamTutup}:00+07:00');

    final sekarang = DateTime.now();

    if (!tutup.isAfter(sekarang)) {
      return 'Selesai';
    }

    if (buka.isAfter(sekarang)) {
      return 'Akan Datang';
    }

    return 'Beroperasi';
  }

  Future<void> _ubah(JadwalTiketModel jadwal) async {
    final hasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => JadwalTiketFormPage(
          provider: widget.provider,
          data: widget.data,
          jadwal: jadwal,
        ),
      ),
    );

    if (mounted && hasil == true) {
      setState(() {
        _future = _ambilDetail();
      });
    }
  }

  Future<void> _hapus() async {
    if (_menghapus) return;

    setState(() {
      _menghapus = true;
    });

    try {
      final berhasil = await hapusJadwalDenganKonfirmasi(
        context: context,
        provider: widget.provider,
        idDestinasi: widget.data.destinasi.id,
        idJadwal: widget.idJadwal,
      );

      if (!mounted) return;

      if (berhasil) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _menghapus = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: const Text(
          'Detail Jadwal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      body: FutureBuilder<JadwalTiketModel>(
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
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _future = _ambilDetail();
                        });
                      },

                      child: const Text('Coba Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          final jadwal = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(18),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 750),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [forest, emerald],
                          ),

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Icon(
                              Icons.event_available_outlined,
                              color: gold,
                              size: 32,
                            ),

                            const SizedBox(height: 14),

                            Text(
                              jadwal.hariOperasional,

                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),

                            Text(
                              widget.data.destinasi.name,
                              style: const TextStyle(color: gold),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              _status(jadwal),

                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      _panel('Periode Jadwal', [
                        _item('Tanggal Mulai', _tanggal(jadwal.tanggalMulai)),

                        _item(
                          'Tanggal Berakhir',
                          _tanggal(jadwal.tanggalBerakhir),
                        ),

                        _item('Hari Operasional', jadwal.hariOperasional),

                        _item(
                          'Tanggal Kunjungan',
                          _tanggal(_tanggalKunjungan(jadwal)),
                        ),

                        _item('Status', _status(jadwal)),
                      ]),

                      const SizedBox(height: 18),

                      _panel('Jam Operasional', [
                        _item('Jam Buka', '${jadwal.jamBuka} WIB'),

                        _item('Jam Tutup', '${jadwal.jamTutup} WIB'),
                      ]),

                      const SizedBox(height: 18),

                      _panel('Kuota Tiket Harian', [
                        Container(
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: sage,

                            borderRadius: BorderRadius.circular(12),
                          ),

                          child: Text(
                            '${jadwal.kuotaTiket} tiket',

                            style: const TextStyle(
                              color: emerald,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Kapasitas awal harian, '
                          'bukan sisa kuota aktual.',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ]),

                      const SizedBox(height: 18),

                      _panel('Informasi Data', [
                        _item('Dibuat Pada', _waktuWib(jadwal.createdAt)),

                        _item(
                          'Terakhir Diperbarui',
                          _waktuWib(jadwal.updatedAt),
                        ),
                      ]),

                      const SizedBox(height: 18),

                      FilledButton.icon(
                        onPressed: _menghapus ? null : () => _ubah(jadwal),

                        style: FilledButton.styleFrom(
                          backgroundColor: forest,
                          foregroundColor: gold,
                          padding: const EdgeInsets.all(16),
                        ),

                        icon: const Icon(Icons.edit_outlined),

                        label: const Text('Ubah Jadwal'),
                      ),

                      const SizedBox(height: 10),

                      OutlinedButton.icon(
                        onPressed: _menghapus ? null : _hapus,

                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade800,

                          side: BorderSide(color: Colors.red.shade300),

                          padding: const EdgeInsets.all(15),
                        ),

                        icon: const Icon(Icons.delete_outline),

                        label: Text(
                          _menghapus ? 'Memeriksa...' : 'Hapus Jadwal',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _panel(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: const Color(0xFFE0E8E1)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Text(
            title,
            style: const TextStyle(
              color: forest,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),

          const Divider(height: 28),

          ...children,
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(label, style: const TextStyle(color: muted, fontSize: 12)),

          const SizedBox(height: 5),

          Text(
            value,

            style: const TextStyle(color: forest, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// Penghapusan harus melalui pemeriksaan dampak
// dan persetujuan pengelola.
Future<bool> hapusJadwalDenganKonfirmasi({
  required BuildContext context,
  required JadwalTiketProvider provider,
  required int idDestinasi,
  required int idJadwal,
}) async {
  try {
    final data = await provider.konfirmasiHapus(
      idDestinasi: idDestinasi,
      idJadwal: idJadwal,
    );

    if (!context.mounted) return false;

    bool disetujui = false;

    final konfirmasi = await showDialog<bool>(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Konfirmasi Penghapusan'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text('Hari: ${data.jadwal.hariOperasional}'),

                    Text(
                      'Jam: ${data.jadwal.jamBuka} - '
                      '${data.jadwal.jamTutup} WIB',
                    ),

                    Text('Kuota: ${data.jadwal.kuotaTiket} tiket'),

                    const SizedBox(height: 15),

                    Text('Metode: ${data.metodePenghapusan}'),

                    Text(
                      'Jumlah jadwal lain: '
                      '${data.jumlahJadwalLain}',
                    ),

                    const SizedBox(height: 10),

                    Text(
                      data.memilikiRiwayat
                          ? 'Jadwal memiliki riwayat pemesanan. '
                                'Riwayat akan dipertahankan.'
                          : 'Jadwal akan dihapus secara permanen.',
                    ),

                    const SizedBox(height: 10),

                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,

                      value: disetujui,

                      onChanged: (value) {
                        setDialogState(() {
                          disetujui = value ?? false;
                        });
                      },

                      title: const Text('Saya menyetujui penghapusan jadwal.'),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),

                  child: const Text('Batal'),
                ),

                FilledButton(
                  onPressed: !disetujui
                      ? null
                      : () => Navigator.of(dialogContext).pop(true),

                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade800,
                  ),

                  child: const Text('Hapus Jadwal'),
                ),
              ],
            );
          },
        );
      },
    );

    if (konfirmasi != true || !context.mounted) {
      return false;
    }

    final message = await provider.hapusJadwal(
      idDestinasi: idDestinasi,
      idJadwal: idJadwal,
      konfirmasi: true,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    return false;
  }
}
