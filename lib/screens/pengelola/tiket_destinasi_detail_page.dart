import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/widgets/media/video_destinasi_preview.dart';
import 'package:pandeglangtrip_mobile/models/tiket_destinasi_model.dart';
import 'package:pandeglangtrip_mobile/providers/tiket_destinasi_provider.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/tiket_destinasi_tambah_page.dart';

class TiketDestinasiDetailPage extends StatefulWidget {
  final int id;
  final TiketDestinasiProvider provider;

  const TiketDestinasiDetailPage({
    super.key,
    required this.id,
    required this.provider,
  });

  @override
  State<TiketDestinasiDetailPage> createState() =>
      _TiketDestinasiDetailPageState();
}

class _TiketDestinasiDetailPageState extends State<TiketDestinasiDetailPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);
  static const danger = Color(0xFFB74747);

  TiketDestinasiModel? _destinasi;
  Uint8List? _foto;

  bool _loading = true;
  bool _memproses = false;

  String? _error;

  bool get _sibuk => _loading || _memproses;

  @override
  void initState() {
    super.initState();
    _ambilDetail();
  }

  // ==================================================
  // MENGAMBIL DETAIL DESTINASI
  // ==================================================

  Future<void> _ambilDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final destinasi = await widget.provider.ambilDetail(widget.id);

      Uint8List? foto;

      if (destinasi.hasFoto) {
        try {
          foto = await widget.provider.ambilFoto(destinasi.id);
        } catch (_) {
          foto = null;
        }
      }

      if (!mounted) return;

      setState(() {
        _destinasi = destinasi;
        _foto = foto;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Detail destinasi gagal dimuat.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _pesan(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error ? danger : forest,
        content: Text(message),
      ),
    );
  }

  // ==================================================
  // UBAH INFORMASI DAN TIKET
  // ==================================================

  Future<void> _bukaUbah(String bagian) async {
    final destinasi = _destinasi;

    if (destinasi == null || _sibuk) return;

    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TiketDestinasiTambahPage(
          provider: widget.provider,
          destinasi: destinasi,
          bagian: bagian,
        ),
      ),
    );

    if (!mounted || berhasil != true) return;

    await _ambilDetail();

    if (!mounted) return;

    _pesan('Perubahan berhasil disimpan.');
  }

  // ==================================================
  // KONFIRMASI PERUBAHAN STATUS
  // ==================================================

  Future<bool> _konfirmasi({
    required String judul,
    required String pesan,
    required String tombol,
  }) async {
    final hasil = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ivory,

          title: Text(
            judul,

            style: const TextStyle(color: forest, fontWeight: FontWeight.w700),
          ),

          content: Text(pesan),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },

              style: FilledButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: gold,
              ),

              child: Text(tombol),
            ),
          ],
        );
      },
    );

    return hasil == true;
  }

  // ==================================================
  // PUBLIKASI DAN PERUBAHAN STATUS
  // ==================================================

  Future<void> _ubahStatus(String aksi) async {
    final destinasi = _destinasi;

    if (destinasi == null || _sibuk) return;

    String judul;
    String pesan;
    String tombol;

    switch (aksi) {
      case 'publikasikan':
        judul = 'Publikasikan Destinasi';

        pesan =
            'Publikasikan ${destinasi.name}? '
            'Sistem akan memeriksa kelengkapan informasi, '
            'media, tiket, jadwal operasional, dan kuota.';

        tombol = 'Publikasikan';
        break;

      case 'nonaktifkan':
        judul = 'Nonaktifkan Destinasi';

        pesan =
            'Nonaktifkan ${destinasi.name}? '
            'Destinasi tidak akan menerima pemesanan baru. '
            'Riwayat pemesanan tetap dipertahankan.';

        tombol = 'Nonaktifkan';
        break;

      case 'aktifkan-kembali':
        judul = 'Aktifkan Kembali Destinasi';

        pesan =
            'Aktifkan kembali ${destinasi.name}? '
            'Sistem akan memeriksa kembali '
            'persyaratan publikasi.';

        tombol = 'Aktifkan Kembali';
        break;

      default:
        return;
    }

    final disetujui = await _konfirmasi(
      judul: judul,
      pesan: pesan,
      tombol: tombol,
    );

    if (!mounted || !disetujui || _sibuk) return;

    setState(() => _memproses = true);

    try {
      String hasil;

      switch (aksi) {
        case 'publikasikan':
          hasil = await widget.provider.publikasikan(destinasi.id);
          break;

        case 'nonaktifkan':
          hasil = await widget.provider.nonaktifkan(destinasi.id);
          break;

        default:
          hasil = await widget.provider.aktifkanKembali(destinasi.id);
      }

      if (!mounted) return;

      await _ambilDetail();

      if (!mounted) return;

      _pesan(hasil);
    } on ApiException catch (e) {
      _pesan(e.message, error: true);
    } catch (_) {
      _pesan('Perubahan status gagal. Silakan coba kembali.', error: true);
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  // ==================================================
  // KONFIRMASI DAN PENGHAPUSAN
  // ==================================================

  Future<void> _hapus() async {
    final destinasi = _destinasi;

    if (destinasi == null || _sibuk) return;

    setState(() => _memproses = true);

    String? pesanBerhasil;

    try {
      final data = await widget.provider.konfirmasiHapus(destinasi.id);

      if (!mounted) return;

      final jenis = data['jenis_penghapusan']?.toString();

      if (jenis != 'hard' && jenis != 'soft') {
        _pesan(
          'Jenis penghapusan belum dapat ditentukan. '
          'Penghapusan dibatalkan.',
          error: true,
        );

        return;
      }

      bool disetujui = false;

      final konfirmasi = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: ivory,

                title: const Text(
                  'Konfirmasi Penghapusan',

                  style: TextStyle(color: danger, fontWeight: FontWeight.w800),
                ),

                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        destinasi.name,

                        style: const TextStyle(
                          color: forest,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        jenis == 'hard'
                            ? 'Destinasi akan dihapus secara '
                                  'permanen karena tidak memiliki '
                                  'riwayat terkait.'
                            : 'Destinasi akan dihapus dari '
                                  'daftar aktif. Informasi, '
                                  'jadwal, media, dan riwayat '
                                  'terkait tetap dipertahankan.',
                      ),

                      const SizedBox(height: 16),

                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,

                        controlAffinity: ListTileControlAffinity.leading,

                        activeColor: emerald,

                        value: disetujui,

                        title: const Text(
                          'Saya telah memahami dampak '
                          'penghapusan dan menyetujui '
                          'penghapusan destinasi ini.',

                          style: TextStyle(fontSize: 13),
                        ),

                        onChanged: (value) {
                          setDialogState(() {
                            disetujui = value ?? false;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(false);
                    },
                    child: const Text('Batal'),
                  ),

                  FilledButton(
                    onPressed: !disetujui
                        ? null
                        : () {
                            Navigator.of(dialogContext).pop(true);
                          },

                    style: FilledButton.styleFrom(
                      backgroundColor: danger,
                      foregroundColor: Colors.white,
                    ),

                    child: const Text('Hapus Destinasi'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (!mounted || konfirmasi != true) return;

      pesanBerhasil = await widget.provider.hapusDestinasi(destinasi.id);
    } on ApiException catch (e) {
      _pesan(e.message, error: true);
    } catch (_) {
      _pesan('Penghapusan destinasi gagal.', error: true);
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }

    if (!mounted || pesanBerhasil == null) return;

    _pesan(pesanBerhasil);

    Navigator.of(context).pop(true);
  }

  // ==================================================
  // TAMPILAN UTAMA
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_memproses,

      child: Scaffold(
        backgroundColor: ivory,

        appBar: AppBar(
          backgroundColor: forest,
          foregroundColor: gold,
          elevation: 0,

          title: const Text(
            'Detail Destinasi',

            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),

        body: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: emerald));
    }

    if (_error != null || _destinasi == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(Icons.error_outline, color: muted, size: 40),

              const SizedBox(height: 12),

              Text(
                _error ?? 'Detail destinasi tidak tersedia.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              FilledButton(
                onPressed: _memproses ? null : _ambilDetail,

                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final destinasi = _destinasi!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),

      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              _buildHero(destinasi),

              const SizedBox(height: 18),

              _buildStatistik(destinasi),

              const SizedBox(height: 18),

              _buildInformasi(destinasi),

              const SizedBox(height: 18),

              _buildMedia(destinasi),

              const SizedBox(height: 18),

              _buildInformasiData(destinasi),

              const SizedBox(height: 18),

              _buildTiket(destinasi),

              const SizedBox(height: 18),

              _buildKelengkapan(destinasi),

              const SizedBox(height: 18),

              _buildPublikasi(destinasi),

              const SizedBox(height: 18),

              _buildPenghapusan(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // HEADER DESTINASI
  // ==================================================

  Widget _buildHero(TiketDestinasiModel destinasi) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3027), Color(0xFF17644E), Color(0xFF208167)],
        ),

        borderRadius: BorderRadius.circular(24),

        boxShadow: const [
          BoxShadow(
            color: Color(0x30103C32),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.location_on_outlined, color: gold, size: 34),

          const SizedBox(height: 16),

          Text(
            destinasi.name,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            destinasi.kategori ?? 'Belum dikategorikan',

            style: const TextStyle(color: gold, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 6),

          Text(
            destinasi.location ?? 'Lokasi belum dilengkapi',

            style: const TextStyle(color: Color(0xFFD4E6DC)),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),

            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(30),
            ),

            child: Text(
              destinasi.statusPublikasi,

              style: const TextStyle(
                color: forest,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // STATISTIK DESTINASI
  // ==================================================

  Widget _buildStatistik(TiketDestinasiModel destinasi) {
    return Row(
      children: [
        Expanded(
          child: _statistik(
            'Jadwal',
            destinasi.schedulesCount,
            Icons.calendar_month_outlined,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _statistik(
            'Pemesanan',
            destinasi.bookingsCount,
            Icons.receipt_long_outlined,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _statistik(
            'Ulasan',
            destinasi.reviewsCount,
            Icons.chat_bubble_outline,
          ),
        ),
      ],
    );
  }

  Widget _statistik(String label, int? jumlah, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: const Color(0xFFE3E7DF)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, color: emerald, size: 22),

          const SizedBox(height: 10),

          Text(
            jumlah?.toString() ?? 'â€”',

            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: forest,
            ),
          ),

          Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        ],
      ),
    );
  }

  // ==================================================
  // INFORMASI DESTINASI
  // ==================================================

  Widget _buildInformasi(TiketDestinasiModel destinasi) {
    return _section(
      title: 'Informasi Destinasi',

      icon: Icons.map_outlined,

      editLabel: 'Ubah',

      onEdit: () => _bukaUbah('informasi'),

      children: [
        _item('Nama Destinasi', destinasi.name),

        _item('Kategori', destinasi.kategori),

        _item('Alamat Destinasi', destinasi.location),

        _item('Deskripsi', destinasi.description),

        _item('Fasilitas', destinasi.fasilitas),

        _item('Ketentuan Umum', destinasi.ketentuanUmum),
      ],
    );
  }

  // ==================================================
  // MEDIA DESTINASI
  // ==================================================

  Widget _buildMedia(TiketDestinasiModel destinasi) {
    return _section(
      title: 'Media Destinasi',

      icon: Icons.perm_media_outlined,

      onEdit: () => _bukaUbah('informasi'),

      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),

          child: _foto != null
              ? Image.memory(
                  _foto!,
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  errorBuilder: (_, error, stackTrace) {
                    return _placeholderFoto('Foto gagal ditampilkan.');
                  },
                )
              : _placeholderFoto(
                  destinasi.hasFoto
                      ? 'Foto gagal dimuat.'
                      : 'Belum ada foto destinasi.',
                ),
        ),

        const SizedBox(height: 16),

        if (destinasi.hasVideo)
          VideoDestinasiPreview.tersimpan(
            key: ValueKey('video-${destinasi.id}-${destinasi.updatedAt}'),
            provider: widget.provider,
            id: destinasi.id,
          )
        else
          _item('Video Destinasi', 'Belum ada video destinasi.'),
      ],
    );
  }

  Widget _placeholderFoto(String pesan) {
    return Container(
      width: double.infinity,
      height: 180,
      color: sage,

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          const Icon(Icons.image_outlined, color: muted, size: 42),

          const SizedBox(height: 10),

          Text(pesan, style: const TextStyle(color: muted)),
        ],
      ),
    );
  }

  // ==================================================
  // INFORMASI WAKTU DATA
  // ==================================================

  String _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return '-';

    // Waktu Pandeglang menggunakan WIB (UTC+7).
    final waktuWib = tanggal.toUtc().add(const Duration(hours: 7));

    return '${DateFormat('dd/MM/yyyy HH:mm').format(waktuWib)} WIB';
  }

  Widget _buildInformasiData(TiketDestinasiModel destinasi) {
    return _section(
      title: 'Informasi Data',

      icon: Icons.history_outlined,

      children: [
        _item('Dibuat pada', _formatTanggal(destinasi.createdAt)),

        _item('Terakhir diperbarui', _formatTanggal(destinasi.updatedAt)),
      ],
    );
  }

  // ==================================================
  // INFORMASI TIKET
  // ==================================================

  Widget _buildTiket(TiketDestinasiModel destinasi) {
    return _section(
      title: 'Informasi Tiket',

      icon: Icons.confirmation_number_outlined,

      editLabel: 'Ubah Tiket',

      onEdit: () => _bukaUbah('tiket'),

      children: [
        Container(
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [forest, emerald]),

            borderRadius: BorderRadius.circular(18),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Row(
                children: [
                  Text(
                    'TIKET MASUK',

                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      fontSize: 12,
                    ),
                  ),

                  Spacer(),

                  Icon(Icons.confirmation_number_outlined, color: gold),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                destinasi.price == null
                    ? 'Belum diatur'
                    : destinasi.hargaRupiah,

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Harga per tiket',

                style: TextStyle(color: Color(0xFFD4E6DC), fontSize: 12),
              ),

              const Divider(height: 26, color: Color(0x55FFFFFF)),

              Row(
                children: [
                  const Text(
                    'Status Tiket',

                    style: TextStyle(color: Colors.white),
                  ),

                  const Spacer(),

                  Text(
                    destinasi.isActive ? 'Aktif' : 'Nonaktif',

                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        _item('Ketentuan Tiket', destinasi.ketentuanTiket),
      ],
    );
  }

  // ==================================================
  // KELENGKAPAN INFORMASI SESUAI BLADE WEBSITE
  // ==================================================

  bool _terisi(String? nilai) {
    return nilai != null && nilai.trim().isNotEmpty;
  }

  Widget _buildKelengkapan(TiketDestinasiModel destinasi) {
    final informasiLengkap = [
      destinasi.name,
      destinasi.kategori,
      destinasi.description,
      destinasi.location,
      destinasi.fasilitas,
      destinasi.ketentuanUmum,
    ].every(_terisi);

    final mediaLengkap = destinasi.hasFoto || destinasi.hasVideo;

    final tiketLengkap =
        destinasi.price != null &&
        destinasi.price! >= 0 &&
        _terisi(destinasi.ketentuanTiket);

    final persyaratan = <String, bool>{
      'Informasi destinasi lengkap': informasiLengkap,

      'Foto atau video tersedia': mediaLengkap,

      'Harga dan ketentuan tiket lengkap': tiketLengkap,

      'Tiket berstatus Aktif': destinasi.isActive,
    };

    final jumlahLengkap = persyaratan.values.where((lengkap) => lengkap).length;

    final nilaiProgress = jumlahLengkap / persyaratan.length;

    final persentase = (nilaiProgress * 100).round();

    return _section(
      title: 'Kelengkapan Informasi',

      icon: Icons.fact_check_outlined,

      children: [
        const Text(
          'Persiapan sebelum publikasi.',

          style: TextStyle(color: muted, fontSize: 13),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            Text(
              '$jumlahLengkap dari ${persyaratan.length} persyaratan',

              style: const TextStyle(
                color: forest,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),

            const Spacer(),

            Text(
              '$persentase%',

              style: const TextStyle(
                color: emerald,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        ClipRRect(
          borderRadius: BorderRadius.circular(20),

          child: LinearProgressIndicator(
            value: nilaiProgress,
            minHeight: 9,
            color: emerald,
            backgroundColor: sage,
          ),
        ),

        const SizedBox(height: 20),

        ...persyaratan.entries.map((item) => _checkItem(item.key, item.value)),

        const SizedBox(height: 5),

        _catatan(
          'Jadwal operasional dan kuota akan '
          'diperiksa ketika publikasi.',
        ),
      ],
    );
  }

  Widget _checkItem(String label, bool lengkap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: lengkap ? sage : ivory,

        borderRadius: BorderRadius.circular(13),

        border: Border.all(
          color: lengkap ? const Color(0xFFC7E3D6) : const Color(0xFFE0E5DF),
        ),
      ),

      child: Row(
        children: [
          Icon(
            lengkap ? Icons.check_circle_outline : Icons.radio_button_unchecked,

            color: lengkap ? emerald : muted,
            size: 23,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,

              style: const TextStyle(
                color: forest,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(width: 5),

          Text(
            lengkap ? 'Lengkap' : 'Belum',

            style: TextStyle(
              color: lengkap ? emerald : muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // STATUS PUBLIKASI
  // ==================================================

  Widget _buildPublikasi(TiketDestinasiModel destinasi) {
    return _section(
      title: 'Status Publikasi',

      icon: Icons.public_outlined,

      children: [
        _item('Status Destinasi', destinasi.statusPublikasi),

        if (destinasi.isDraft) ...[
          _catatan(
            'Destinasi masih dalam tahap persiapan. '
            'Lengkapi seluruh persyaratan sebelum '
            'mempublikasikannya.',
          ),

          const SizedBox(height: 15),

          _tombolAksi(
            label: 'Publikasikan Destinasi',
            icon: Icons.publish_outlined,
            onPressed: () => _ubahStatus('publikasikan'),
          ),
        ],

        if (destinasi.isPublished) ...[
          _catatan(
            'Destinasi berstatus Dipublikasikan. '
            'Publikasi dapat dihentikan '
            'tanpa menghapus riwayat.',
          ),

          const SizedBox(height: 15),

          _tombolAksi(
            label: 'Nonaktifkan Destinasi',
            icon: Icons.pause_circle_outline,
            onPressed: () => _ubahStatus('nonaktifkan'),
            background: darkGold,
            foreground: Colors.white,
          ),
        ],

        if (destinasi.isNonaktif) ...[
          _catatan(
            'Destinasi berstatus Nonaktif. '
            'Sistem akan memeriksa kembali '
            'persyaratan publikasi sebelum '
            'mengaktifkannya.',
          ),

          const SizedBox(height: 15),

          _tombolAksi(
            label: 'Aktifkan Kembali',
            icon: Icons.check_circle_outline,
            onPressed: () => _ubahStatus('aktifkan-kembali'),
          ),
        ],

        if (_memproses) ...[
          const SizedBox(height: 15),

          const LinearProgressIndicator(color: emerald),
        ],
      ],
    );
  }

  // ==================================================
  // PENGHAPUSAN DESTINASI
  // ==================================================

  Widget _buildPenghapusan() {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F5),

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: const Color(0xFFE9CACA)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: danger),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Penghapusan Destinasi',

                  style: TextStyle(
                    color: danger,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            'Sistem akan memeriksa riwayat pemesanan '
            'dan keterkaitan data sebelum destinasi '
            'dapat dihapus.',

            style: TextStyle(color: muted, fontSize: 13, height: 1.5),
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: _sibuk ? null : _hapus,

            icon: const Icon(Icons.delete_outline),

            label: const Text('Hapus Destinasi'),

            style: OutlinedButton.styleFrom(
              foregroundColor: danger,

              side: const BorderSide(color: danger),

              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // KOMPONEN PENDUKUNG TAMPILAN
  // ==================================================

  Widget _tombolAksi({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color background = forest,
    Color foreground = gold,
  }) {
    return FilledButton.icon(
      onPressed: _sibuk ? null : onPressed,

      icon: Icon(icon),

      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),

      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,

        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 12),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _catatan(String pesan) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: const Color(0xFFF5ECD5),

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: gold),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline, color: darkGold, size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              pesan,

              style: const TextStyle(
                color: darkGold,
                height: 1.5,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> children,
    String editLabel = 'Ubah',
    VoidCallback? onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(23),

        border: Border.all(color: const Color(0xFFE3E7DF)),

        boxShadow: const [
          BoxShadow(
            color: Color(0x17103C32),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),

                decoration: BoxDecoration(
                  color: forest,

                  borderRadius: BorderRadius.circular(13),
                ),

                child: Icon(icon, color: gold, size: 22),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    color: forest,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              if (onEdit != null)
                TextButton.icon(
                  onPressed: _sibuk ? null : onEdit,

                  icon: const Icon(Icons.edit_outlined, size: 16),

                  label: Text(editLabel),

                  style: TextButton.styleFrom(
                    foregroundColor: darkGold,

                    backgroundColor: const Color(0xFFF5ECD5),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          const Divider(color: gold),

          const SizedBox(height: 14),

          ...children,
        ],
      ),
    );
  }

  Widget _item(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style: const TextStyle(
              color: darkGold,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            !_terisi(value) ? 'Belum dilengkapi' : value!,

            style: const TextStyle(color: forest, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
