import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../models/tanggapan_ulasan_model.dart';
import '../../models/ulasan_wisata_model.dart';
import '../../providers/tanggapan_ulasan_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/media/video_destinasi_preview.dart';

class TanggapanUlasanDetailPage extends StatefulWidget {
  final TanggapanUlasanProvider provider;
  final int idUlasan;
  final bool histori;

  const TanggapanUlasanDetailPage({
    super.key,
    required this.provider,
    required this.idUlasan,
    this.histori = false,
  });

  @override
  State<TanggapanUlasanDetailPage> createState() =>
      _TanggapanUlasanDetailPageState();
}

class _TanggapanUlasanDetailPageState extends State<TanggapanUlasanDetailPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  late Future<DetailTanggapanModel> _future;

  bool _sibuk = false;

  @override
  void initState() {
    super.initState();

    _future = _ambilDetail();
  }

  Future<DetailTanggapanModel> _ambilDetail() {
    return widget.provider.ambilDetail(
      widget.idUlasan,
      histori: widget.histori,
    );
  }

  void _muatUlang() {
    setState(() {
      _future = _ambilDetail();
    });
  }

  String _tanggal(DateTime? tanggal) {
    if (tanggal == null) return '-';

    final waktu = tanggal.toLocal();

    final date = MaterialLocalizations.of(context).formatMediumDate(waktu);

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$date, $jam:$menit';
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _jalankan(Future<String?> Function() aksi) async {
    if (_sibuk) return;

    setState(() {
      _sibuk = true;
    });

    try {
      final hasil = await aksi();

      if (!mounted) return;

      if (hasil != null) {
        _pesan(hasil);
        _muatUlang();
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      _pesan(e.message);
    } catch (_) {
      if (!mounted) return;

      _pesan('Tindakan gagal. Silakan coba kembali.');
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
        });
      }
    }
  }

  Future<String?> _dialogTeks({required String judul, String nilaiAwal = ''}) {
    final formKey = GlobalKey<FormState>();

    String teks = nilaiAwal;

    return showDialog<String>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          title: Text(judul, style: const TextStyle(color: forest)),

          content: SizedBox(
            width: 440,

            child: Form(
              key: formKey,

              child: TextFormField(
                initialValue: nilaiAwal,
                maxLength: 1000,
                minLines: 4,
                maxLines: 6,

                decoration: const InputDecoration(
                  hintText: 'Tuliskan tanggapan Anda...',
                  border: OutlineInputBorder(),
                ),

                onChanged: (value) {
                  teks = value;
                },

                validator: (value) {
                  final isi = value?.trim() ?? '';

                  if (isi.isEmpty) {
                    return 'Isi tanggapan wajib diisi.';
                  }

                  if (isi.length > 1000) {
                    return 'Maksimal 1000 karakter.';
                  }

                  return null;
                },
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: gold,
              ),

              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, teks.trim());
                }
              },

              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _tambahTanggapan() async {
    final teks = await _dialogTeks(judul: 'Tanggapi Ulasan');

    if (teks == null || !mounted) return;

    await _jalankan(
      () => widget.provider.tambahTanggapan(
        idUlasan: widget.idUlasan,
        teksPesan: teks,
      ),
    );
  }

  Future<void> _balas(PercakapanUlasanModel pesan) async {
    final teks = await _dialogTeks(judul: 'Balas ${pesan.namaPengirim}');

    if (teks == null || !mounted) return;

    await _jalankan(
      () => widget.provider.tambahBalasan(
        idUlasan: widget.idUlasan,
        idPesanInduk: pesan.idPesan,
        teksPesan: teks,
      ),
    );
  }

  Future<void> _ubah(PercakapanUlasanModel pesan) async {
    final teks = await _dialogTeks(
      judul: 'Ubah Tanggapan',
      nilaiAwal: pesan.teksPesan ?? '',
    );

    if (teks == null || !mounted) return;

    await _jalankan(
      () => widget.provider.ubahTanggapan(
        idPesan: pesan.idPesan,
        teksPesan: teks,
      ),
    );
  }

  Future<void> _hapus(PercakapanUlasanModel pesan) async {
    await _jalankan(() async {
      final konfirmasi = await widget.provider.konfirmasiHapus(pesan.idPesan);

      if (!mounted) return null;

      final setuju = await showDialog<bool>(
        context: context,

        builder: (dialogContext) => AlertDialog(
          title: const Text('Hapus Tanggapan?'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                konfirmasi.pesan.teksPesan ?? '',
                style: const TextStyle(color: forest),
              ),

              const SizedBox(height: 16),

              Text(
                konfirmasi.softDelete
                    ? 'Pesan memiliki keterkaitan dengan balasan. '
                          'Pesan akan ditandai sebagai dihapus, '
                          'tetapi struktur percakapan tetap disimpan.'
                    : 'Pesan ini akan dihapus secara permanen.',
              ),

              const SizedBox(height: 12),

              const Text('Apakah Anda yakin ingin menghapus pesan ini?'),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),

              child: const Text('Batal'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),

              onPressed: () => Navigator.pop(dialogContext, true),

              child: const Text('Ya, Hapus'),
            ),
          ],
        ),
      );

      if (setuju != true || !mounted) {
        return null;
      }

      return widget.provider.hapusTanggapan(pesan.idPesan);
    });
  }

  Widget _section(String judul, IconData ikon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3E7E1)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color: forest,
                  borderRadius: BorderRadius.circular(10),
                ),

                child: Icon(ikon, color: gold, size: 20),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  judul,

                  style: const TextStyle(
                    color: forest,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Divider(color: gold, height: 30),

          ...children,
        ],
      ),
    );
  }

  Widget _item(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style: const TextStyle(
              color: darkGold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 5),

          Text(isi, style: const TextStyle(color: forest, height: 1.5)),
        ],
      ),
    );
  }

  Widget _catatan(String isi, {Color warna = darkGold}) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: warna.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withAlpha(65)),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline, size: 20, color: warna),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              isi,

              style: TextStyle(color: warna, height: 1.5, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: Text(
          widget.histori ? 'Detail Histori Ulasan' : 'Detail Ulasan',

          style: const TextStyle(color: gold, fontWeight: FontWeight.w700),
        ),
      ),

      body: FutureBuilder<DetailTanggapanModel>(
        future: _future,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          if (snapshot.hasError &&
              snapshot.connectionState != ConnectionState.waiting) {
            final error = snapshot.error;

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Text(
                      error is ApiException
                          ? error.message
                          : 'Detail ulasan gagal dimuat.',

                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    FilledButton(
                      onPressed: _muatUlang,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final detail = snapshot.data;

          if (detail == null) {
            return const SizedBox.shrink();
          }

          final hanyaBaca =
              widget.histori || detail.hanyaBaca || detail.ulasan.isDeleted;

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      if (_sibuk ||
                          snapshot.connectionState == ConnectionState.waiting)
                        const LinearProgressIndicator(color: emerald),

                      if (hanyaBaca) ...[
                        _catatan(
                          'Ulasan berada dalam histori dan '
                          'hanya dapat dilihat.',
                        ),

                        const SizedBox(height: 15),
                      ],

                      _informasiUlasan(detail),

                      _informasiDestinasi(detail),

                      _informasiSentimen(detail.ulasan),

                      _percakapan(detail, hanyaBaca),

                      const SizedBox(height: 20),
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

  Widget _informasiUlasan(DetailTanggapanModel detail) {
    final item = detail.ulasan;

    return _section('Ulasan Wisatawan', Icons.rate_review_outlined, [
      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const CircleAvatar(
          backgroundColor: sage,
          foregroundColor: emerald,
          child: Icon(Icons.person_outline),
        ),

        title: Text(
          item.namaWisatawan,
          style: const TextStyle(color: forest, fontWeight: FontWeight.bold),
        ),

        subtitle: Text(
          _tanggal(item.createdAt),
          style: const TextStyle(color: muted),
        ),
      ),

      if (item.telahDiedit)
        const Text(
          'Telah Diedit',
          style: TextStyle(color: muted, fontSize: 12),
        ),

      const SizedBox(height: 15),

      Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: sage,
          borderRadius: BorderRadius.circular(12),
        ),

        child: Row(
          children: [
            Text(
              '${item.rating} / 5',

              style: const TextStyle(
                color: forest,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 12),

            for (int i = 1; i <= 5; i++)
              Icon(
                i <= item.rating
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,

                color: darkGold,
                size: 20,
              ),
          ],
        ),
      ),

      const SizedBox(height: 17),

      _item('Isi Ulasan', item.teksUlasan ?? 'Tidak ada teks ulasan.'),

      if (detail.media.isNotEmpty) ...[
        const SizedBox(height: 6),

        Text(
          'Media Ulasan (${detail.media.length})',
          style: const TextStyle(color: forest, fontWeight: FontWeight.w700),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,

          children: detail.media.map((media) {
            if (media.isFoto) {
              return _FotoTanggapan(
                key: ValueKey(media.idMedia),

                provider: widget.provider,

                idMedia: media.idMedia,
              );
            }

            if (media.isVideo) {
              return SizedBox(
                width: 300,

                child: VideoDestinasiPreview(
                  key: ValueKey(media.idMedia),

                  ambilVideo: () => widget.provider.ambilVideo(media.idMedia),
                ),
              );
            }

            return const SizedBox.shrink();
          }).toList(),
        ),
      ],
    ]);
  }

  Widget _informasiDestinasi(DetailTanggapanModel detail) {
    final item = detail.ulasan;

    return _section('Informasi Destinasi', Icons.location_on_outlined, [
      _item('Nama Destinasi', detail.destinasi.name),

      _item('Lokasi', detail.destinasi.location ?? '-'),

      _item('ID Ulasan', '#${item.idUlasan}'),

      _item('ID Pemesanan', '#${item.idPemesanan}'),

      _item('Kode Pemesanan', item.bookingCode ?? '-'),

      _item('Status Ulasan', item.isDeleted ? 'Dihapus' : 'Aktif'),

      _item('Status Tanggapan', item.labelStatusTanggapan),
    ]);
  }

  Widget _informasiSentimen(TanggapanUlasanModel item) {
    final Color warna;

    switch (item.sentimen?.toLowerCase()) {
      case 'positif':
        warna = emerald;
        break;

      case 'netral':
        warna = darkGold;
        break;

      case 'negatif':
        warna = Colors.red.shade700;
        break;

      default:
        warna = muted;
    }

    return _section('Analisis Sentimen', Icons.analytics_outlined, [
      Chip(
        backgroundColor: warna.withAlpha(24),

        label: Text(
          item.labelSentimen,

          style: TextStyle(color: warna, fontWeight: FontWeight.w600),
        ),
      ),

      const SizedBox(height: 12),

      _catatan(
        item.sentimen == null || item.sentimen!.isEmpty
            ? 'Hasil analisis sentimen belum tersedia '
                  'untuk ulasan ini. Tanggapan dan balasan '
                  'dalam percakapan tidak dianalisis.'
            : 'Hasil analisis terhadap isi ulasan wisatawan. '
                  'Tanggapan dan balasan tidak dianalisis.',

        warna: muted,
      ),
    ]);
  }

  Widget _percakapan(DetailTanggapanModel detail, bool hanyaBaca) {
    final aktif = detail.percakapan.where((pesan) => !pesan.isDeleted).length;

    return _section('Tanggapan dan Percakapan', Icons.forum_outlined, [
      Text(
        '$aktif pesan aktif',
        style: const TextStyle(color: muted, fontSize: 12),
      ),

      const SizedBox(height: 15),

      if (detail.percakapan.isEmpty)
        _catatan('Belum ada tanggapan atau percakapan.', warna: muted)
      else
        ...detail.percakapan.map(
          (pesan) => _kartuPesan(pesan, detail, hanyaBaca),
        ),

      if (!hanyaBaca) ...[
        const SizedBox(height: 15),

        if (!detail.adaTanggapanPengelola)
          SizedBox(
            width: double.infinity,

            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: gold,
              ),

              onPressed: _sibuk ? null : _tambahTanggapan,

              icon: const Icon(Icons.reply),

              label: const Text('Tanggapi Ulasan'),
            ),
          )
        else
          _catatan(
            'Pilih tindakan Balas pada pesan wisatawan '
            'untuk melanjutkan percakapan.',
          ),
      ],
    ]);
  }

  Widget _kartuPesan(
    PercakapanUlasanModel pesan,
    DetailTanggapanModel detail,
    bool hanyaBaca,
  ) {
    final sendiri = pesan.milikSaya;

    final dapatDiedit = !hanyaBaca && sendiri && !pesan.isDeleted;

    final dapatDibalas =
        !hanyaBaca &&
        !pesan.isPengelola &&
        !pesan.isDeleted &&
        detail.adaTanggapanPengelola;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: sendiri ? Alignment.centerRight : Alignment.centerLeft,

          child: Container(
            width: constraints.maxWidth * 0.94,

            margin: const EdgeInsets.only(bottom: 14),

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: sendiri ? sage : ivory,

              borderRadius: BorderRadius.circular(14),

              border: Border.all(color: const Color(0xFFE0E6E0)),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  pesan.namaPengirim,

                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '${pesan.isPengelola ? 'Pengelola' : 'Wisatawan'}'
                  '${sendiri ? ' · Anda' : ''}',

                  style: const TextStyle(color: muted, fontSize: 11),
                ),

                if (pesan.idPesanInduk != null) ...[
                  const SizedBox(height: 7),

                  Text(
                    'Membalas pesan #${pesan.idPesanInduk}',

                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                Text(
                  pesan.isDeleted
                      ? 'Pesan telah dihapus.'
                      : pesan.teksPesan ?? '',

                  style: TextStyle(
                    color: pesan.isDeleted ? muted : forest,
                    height: 1.5,

                    fontStyle: pesan.isDeleted
                        ? FontStyle.italic
                        : FontStyle.normal,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${_tanggal(pesan.createdAt)}'
                  '${pesan.isEdited ? ' · Diedit' : ''}',

                  style: const TextStyle(color: muted, fontSize: 10),
                ),

                if (dapatDiedit || dapatDibalas)
                  Wrap(
                    spacing: 6,

                    children: [
                      if (dapatDibalas)
                        TextButton.icon(
                          onPressed: _sibuk ? null : () => _balas(pesan),

                          icon: const Icon(Icons.reply, size: 16),

                          label: const Text('Balas'),
                        ),

                      if (dapatDiedit) ...[
                        TextButton.icon(
                          onPressed: _sibuk ? null : () => _ubah(pesan),

                          icon: const Icon(Icons.edit_outlined, size: 16),

                          label: const Text('Ubah'),
                        ),

                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                          ),

                          onPressed: _sibuk ? null : () => _hapus(pesan),

                          icon: const Icon(Icons.delete_outline, size: 16),

                          label: const Text('Hapus'),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Menampilkan foto ulasan melalui API pengelola.
class _FotoTanggapan extends StatefulWidget {
  final TanggapanUlasanProvider provider;
  final int idMedia;

  const _FotoTanggapan({
    super.key,
    required this.provider,
    required this.idMedia,
  });

  @override
  State<_FotoTanggapan> createState() => _FotoTanggapanState();
}

class _FotoTanggapanState extends State<_FotoTanggapan> {
  late Future<Uint8List> _future;

  @override
  void initState() {
    super.initState();

    _future = widget.provider.ambilFoto(widget.idMedia);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _future,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SizedBox(
            width: 130,
            height: 110,

            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _future = widget.provider.ambilFoto(widget.idMedia);
                });
              },

              icon: const Icon(Icons.refresh),

              label: const Text('Coba lagi'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox(
            width: 130,
            height: 110,

            child: Center(child: CircularProgressIndicator()),
          );
        }

        final bytes = snapshot.data!;

        return InkWell(
          onTap: () {
            showDialog<void>(
              context: context,

              builder: (dialogContext) => Dialog(
                child: Stack(
                  children: [
                    InteractiveViewer(
                      child: Image.memory(bytes, fit: BoxFit.contain),
                    ),

                    Positioned(
                      right: 5,
                      top: 5,

                      child: IconButton.filled(
                        onPressed: () => Navigator.pop(dialogContext),

                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },

          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),

            child: Image.memory(
              bytes,
              width: 130,
              height: 110,
              fit: BoxFit.cover,

              errorBuilder: (_, _, _) => const SizedBox(
                width: 130,
                height: 110,

                child: Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        );
      },
    );
  }
}
