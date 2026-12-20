import 'package:flutter/material.dart';

import '../../models/ulasan_wisata_model.dart';
import '../../providers/ulasan_wisata_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/media/video_destinasi_preview.dart';
import '../../utils/formatters.dart';
import 'ulasan_wisata_form_page.dart';

// ==================================================
// WIDGET RATING
// ==================================================

class RatingUlasan extends StatelessWidget {
  final int rating;

  const RatingUlasan({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating ? Icons.star_rounded : Icons.star_border_rounded,
            color: const Color(0xFFD4A437),
            size: 22,
          );
        }),
        const SizedBox(width: 6),
        Text(
          '$rating/5',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

// ==================================================
// WIDGET MEDIA
// ==================================================

class MediaUlasanView extends StatelessWidget {
  final UlasanWisataProvider provider;
  final List<MediaUlasanModel> media;
  final bool publik;

  const MediaUlasanView({
    super.key,
    required this.provider,
    required this.media,
    this.publik = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: media.map((item) {
        if (item.isFoto) {
          return FutureBuilder(
            future: provider.ambilFoto(item.idMedia, publik: publik),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SizedBox(
                  width: 105,
                  height: 105,
                  child: Center(child: Icon(Icons.broken_image_outlined)),
                );
              }

              if (!snapshot.hasData) {
                return const SizedBox(
                  width: 105,
                  height: 105,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final bytes = snapshot.data!;

              return InkWell(
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) {
                      return Dialog(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                icon: const Icon(Icons.close),
                              ),
                            ),
                            Flexible(
                              child: InteractiveViewer(
                                child: Image.memory(bytes, fit: BoxFit.contain),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    bytes,
                    width: 105,
                    height: 105,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          );
        }

        return SizedBox(
          width: double.infinity,
          child: VideoDestinasiPreview(
            key: ValueKey('video_ulasan_${item.idMedia}'),
            ambilVideo: () => provider.ambilVideo(item.idMedia, publik: publik),
          ),
        );
      }).toList(),
    );
  }
}

// ==================================================
// KONFIRMASI PENGHAPUSAN
// ==================================================

Future<bool> tampilkanKonfirmasiHapusUlasan({
  required BuildContext context,
  required UlasanWisataProvider provider,
  required String jenis,
  required int id,
}) async {
  final data = await provider.konfirmasiHapus(jenis, id);

  if (!context.mounted) return false;

  final target = jenis == 'ulasan' ? 'ulasan' : 'balasan';

  final disetujui = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Colors.red.shade700,
          size: 36,
        ),
        title: Text('Hapus $target?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.isSoftDelete
                  ? 'Data memiliki keterkaitan percakapan '
                        'sehingga akan diarsipkan.'
                  : 'Data akan dihapus secara permanen.',
            ),
            const SizedBox(height: 12),
            const Text('Apakah Anda yakin ingin melanjutkan?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      );
    },
  );

  return disetujui == true;
}

// ==================================================
// DETAIL DAN HISTORI ULASAN
// ==================================================

class UlasanWisataDetailPage extends StatefulWidget {
  final UlasanWisataProvider provider;
  final int idUlasan;
  final bool histori;

  const UlasanWisataDetailPage({
    super.key,
    required this.provider,
    required this.idUlasan,
    this.histori = false,
  });

  @override
  State<UlasanWisataDetailPage> createState() => _UlasanWisataDetailPageState();
}

class _UlasanWisataDetailPageState extends State<UlasanWisataDetailPage> {
  late Future<DetailUlasanModel> _future;

  final _balasanController = TextEditingController();

  bool _memproses = false;

  @override
  void initState() {
    super.initState();

    _future = _ambilData();
  }

  @override
  void dispose() {
    _balasanController.dispose();

    super.dispose();
  }

  Future<DetailUlasanModel> _ambilData() {
    return widget.histori
        ? widget.provider.ambilHistori(widget.idUlasan)
        : widget.provider.ambilDetail(widget.idUlasan);
  }

  Future<void> _refresh() async {
    final future = _ambilData();

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Kesalahan ditampilkan oleh FutureBuilder.
    }
  }

  void _pesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _ubahUlasan(DetailUlasanModel data) async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UlasanWisataFormPage(
          provider: widget.provider,
          pemesanan: data.pemesanan,
          ulasan: data.ulasan,
          media: data.media,
        ),
      ),
    );

    if (berhasil == true && mounted) {
      await _refresh();
    }
  }

  Future<void> _hapusUlasan() async {
    if (_memproses) return;

    setState(() => _memproses = true);

    try {
      final setuju = await tampilkanKonfirmasiHapusUlasan(
        context: context,
        provider: widget.provider,
        jenis: 'ulasan',
        id: widget.idUlasan,
      );

      if (!setuju || !mounted) return;

      final pesan = await widget.provider.hapusUlasan(widget.idUlasan);

      if (!mounted) return;

      _pesan(pesan);
      Navigator.pop(context, true);
    } catch (e) {
      _pesan(e.toString());
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  Future<void> _kirimBalasan() async {
    if (_memproses) return;

    final teks = _balasanController.text.trim();

    if (teks.isEmpty) {
      _pesan('Balasan wajib diisi.');
      return;
    }

    setState(() => _memproses = true);

    try {
      final pesan = await widget.provider.tambahBalasan(
        idUlasan: widget.idUlasan,
        teksPesan: teks,
      );

      if (!mounted) return;

      _balasanController.clear();

      _pesan(pesan);

      await _refresh();
    } catch (e) {
      _pesan(e.toString());
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  Future<void> _ubahBalasan(PercakapanUlasanModel data) async {
    if (_memproses) return;

    String teksBaru = data.teksPesan ?? '';

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Balasan'),
          content: TextFormField(
            initialValue: teksBaru,
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            onChanged: (value) => teksBaru = value,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (teksBaru.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, teksBaru.trim());
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (hasil == null || !mounted) return;

    setState(() => _memproses = true);

    try {
      final pesan = await widget.provider.ubahBalasan(
        idPesan: data.idPesan,
        teksPesan: hasil,
      );

      _pesan(pesan);

      if (mounted) await _refresh();
    } catch (e) {
      _pesan(e.toString());
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  Future<void> _hapusBalasan(int idPesan) async {
    if (_memproses) return;

    setState(() => _memproses = true);

    try {
      final setuju = await tampilkanKonfirmasiHapusUlasan(
        context: context,
        provider: widget.provider,
        jenis: 'pesan',
        id: idPesan,
      );

      if (!setuju || !mounted) return;

      final pesan = await widget.provider.hapusBalasan(idPesan);

      _pesan(pesan);

      if (mounted) await _refresh();
    } catch (e) {
      _pesan(e.toString());
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.histori ? 'Histori Ulasan Wisata' : 'Detail Ulasan Wisata',
        ),
      ),
      body: FutureBuilder<DetailUlasanModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error?.toString() ?? 'Data tidak tersedia.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _refresh,
                      child: const Text('Coba kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          final hanyaBaca =
              widget.histori || data.hanyaBaca || data.ulasan.isDeleted;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hanyaBaca) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.sageNote,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Ulasan telah diarsipkan. '
                              'Informasi ini hanya dapat dibaca.',
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        _informasiUlasan(data, hanyaBaca),

                        const SizedBox(height: 16),

                        _percakapan(data, hanyaBaca),

                        const SizedBox(height: 20),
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

  Widget _informasiUlasan(DetailUlasanModel data, bool hanyaBaca) {
    final ulasan = data.ulasan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.pemesanan.namaDestinasi,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data.pemesanan.bookingCode,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Chip(
              label: Text(hanyaBaca ? 'Diarsipkan' : 'Aktif'),
              backgroundColor: AppColors.mintSoft,
              side: BorderSide.none,
            ),
            const Divider(height: 28),
            RatingUlasan(rating: ulasan.rating),
            const SizedBox(height: 12),
            Text(
              AppFormatters.formatDateTime(ulasan.createdAt?.toIso8601String()),
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            if (ulasan.isEdited)
              const Text(
                'Telah diedit',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            const SizedBox(height: 16),
            Text(ulasan.teksUlasan, style: const TextStyle(height: 1.6)),
            if (data.media.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Dokumentasi Perjalanan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              MediaUlasanView(provider: widget.provider, media: data.media),
            ],
            if (!hanyaBaca) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: _memproses ? null : () => _ubahUlasan(data),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Ubah Ulasan'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _memproses ? null : _hapusUlasan,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Ulasan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _percakapan(DetailUlasanModel data, bool hanyaBaca) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tanggapan dan Percakapan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Riwayat komunikasi antara Anda dan pengelola.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            if (data.percakapan.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('Belum ada tanggapan.')),
              )
            else
              ...data.percakapan.map((pesan) => _itemPesan(pesan, hanyaBaca)),
            if (!hanyaBaca && data.adaTanggapanPengelola) ...[
              const SizedBox(height: 18),
              const Text(
                'Tulis Balasan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _balasanController,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                enabled: !_memproses,
                decoration: const InputDecoration(
                  hintText: 'Tuliskan balasan Anda kepada pengelola...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _memproses ? null : _kirimBalasan,
                icon: const Icon(Icons.send_outlined),
                label: Text(_memproses ? 'Memproses...' : 'Kirim Balasan'),
              ),
            ] else if (!hanyaBaca) ...[
              const SizedBox(height: 10),
              const Text(
                'Anda dapat mengirimkan balasan setelah '
                'pengelola memberikan tanggapan.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemPesan(PercakapanUlasanModel pesan, bool hanyaBaca) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pesan.isDeleted
            ? AppColors.pageBg
            : pesan.isPengelola
            ? AppColors.mintSoft
            : AppColors.sageNote,
        borderRadius: BorderRadius.circular(14),
      ),
      child: pesan.isDeleted
          ? const Row(
              children: [
                Icon(Icons.delete_outline, color: AppColors.muted),
                SizedBox(width: 8),
                Expanded(child: Text('Pesan telah dihapus.')),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pesan.namaPengirim,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  pesan.isPengelola
                      ? 'Pengelola'
                      : pesan.milikSaya
                      ? 'Wisatawan · Anda'
                      : 'Wisatawan',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Text(
                  pesan.teksPesan ?? '',
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 10),
                Text(
                  AppFormatters.formatDateTime(
                    pesan.createdAt?.toIso8601String(),
                  ),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                if (pesan.isEdited)
                  const Text(
                    'Telah diedit',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                if (!hanyaBaca && pesan.milikSaya && !pesan.isPengelola)
                  Wrap(
                    children: [
                      TextButton.icon(
                        onPressed: _memproses
                            ? null
                            : () => _ubahBalasan(pesan),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Ubah'),
                      ),
                      TextButton.icon(
                        onPressed: _memproses
                            ? null
                            : () => _hapusBalasan(pesan.idPesan),
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
    );
  }
}
