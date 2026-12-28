import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../models/ulasan_wisata_model.dart';
import '../../providers/ulasan_wisata_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/media/video_destinasi_preview.dart';

class UlasanWisataFormPage extends StatelessWidget {
  final UlasanWisataProvider provider;
  final PemesananUlasanModel pemesanan;
  final UlasanWisataModel ulasan;
  final List<MediaUlasanModel> media;

  const UlasanWisataFormPage({
    super.key,
    required this.provider,
    required this.pemesanan,
    required this.ulasan,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Ulasan Wisata')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: UlasanWisataForm(
                provider: provider,
                pemesanan: pemesanan,
                ulasan: ulasan,
                media: media,
                onSaved: () async {
                  if (context.mounted) {
                    Navigator.pop(context, true);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UlasanWisataForm extends StatefulWidget {
  final UlasanWisataProvider provider;
  final PemesananUlasanModel pemesanan;
  final UlasanWisataModel? ulasan;
  final List<MediaUlasanModel> media;
  final Future<void> Function() onSaved;

  const UlasanWisataForm({
    super.key,
    required this.provider,
    required this.pemesanan,
    this.ulasan,
    this.media = const [],
    required this.onSaved,
  });

  @override
  State<UlasanWisataForm> createState() => _UlasanWisataFormState();
}

class _UlasanWisataFormState extends State<UlasanWisataForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _teksController;

  final List<PlatformFile> _foto = [];
  final Set<int> _hapusMedia = {};

  PlatformFile? _video;

  int _rating = 0;

  bool _menyimpan = false;
  bool _memilihBerkas = false;

  bool get _isEdit => widget.ulasan != null;

  List<MediaUlasanModel> get _mediaTersimpan {
    return widget.media
        .where((media) => !_hapusMedia.contains(media.idMedia))
        .toList();
  }

  int get _jumlahFoto {
    return _mediaTersimpan.where((media) => media.isFoto).length + _foto.length;
  }

  bool get _adaVideo {
    return _video != null || _mediaTersimpan.any((media) => media.isVideo);
  }

  @override
  void initState() {
    super.initState();

    _rating = widget.ulasan?.rating ?? 0;

    _teksController = TextEditingController(
      text: widget.ulasan?.teksUlasan ?? '',
    );
  }

  @override
  void dispose() {
    _teksController.dispose();

    super.dispose();
  }

  void _pesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  String get _labelRating {
    switch (_rating) {
      case 1:
        return 'Sangat kurang';
      case 2:
        return 'Kurang';
      case 3:
        return 'Cukup';
      case 4:
        return 'Baik';
      case 5:
        return 'Sangat baik';
      default:
        return 'Pilih penilaian';
    }
  }

  Future<void> _pilihMedia({required bool isFoto}) async {
    if (_menyimpan || _memilihBerkas) return;

    if (isFoto && _jumlahFoto >= 5) {
      _pesan('Maksimal 5 foto ulasan.');
      return;
    }

    if (!isFoto && _adaVideo) {
      _pesan('Hapus video sebelumnya terlebih dahulu.');
      return;
    }

    setState(() => _memilihBerkas = true);

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: isFoto ? ['jpg', 'jpeg', 'png'] : ['mp4'],
      );

      if (file == null || !mounted) return;

      final ekstensi = file.name.split('.').last.toLowerCase();

      final valid = isFoto
          ? ['jpg', 'jpeg', 'png'].contains(ekstensi)
          : ekstensi == 'mp4';

      if (!valid) {
        _pesan('Format berkas tidak sesuai.');
        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty) {
        _pesan('Berkas tidak boleh kosong.');
        return;
      }

      final maksimalBytes = isFoto ? 2 * 1024 * 1024 : 20 * 1024 * 1024;

      if (bytes.length > maksimalBytes) {
        _pesan(
          isFoto
              ? 'Ukuran foto maksimal 2 MB.'
              : 'Ukuran video maksimal 20 MB.',
        );
        return;
      }

      setState(() {
        if (isFoto) {
          _foto.add(file);
        } else {
          _video = file;
        }
      });
    } catch (_) {
      _pesan('Berkas gagal dipilih.');
    } finally {
      if (mounted) {
        setState(() => _memilihBerkas = false);
      }
    }
  }

  Future<void> _simpan() async {
    if (_menyimpan || _memilihBerkas) return;

    if (_rating == 0) {
      _pesan('Silakan pilih rating terlebih dahulu.');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _menyimpan = true);

    try {
      String pesan;

      if (_isEdit) {
        pesan = await widget.provider.ubahUlasan(
          idUlasan: widget.ulasan!.idUlasan,
          rating: _rating,
          teksUlasan: _teksController.text,
          foto: _foto,
          video: _video,
          hapusMedia: _hapusMedia.toList(),
        );
      } else {
        await widget.provider.tambahUlasan(
          idPemesanan: widget.pemesanan.id,
          rating: _rating,
          teksUlasan: _teksController.text,
          foto: _foto,
          video: _video,
        );

        pesan = 'Ulasan wisata berhasil ditambahkan.';
      }

      if (!mounted) return;

      _pesan(pesan);

      await widget.onSaved();
    } on ApiException catch (e) {
      _pesan(e.message);
    } catch (_) {
      _pesan('Ulasan gagal disimpan. Silakan coba kembali.');
    } finally {
      if (mounted) {
        setState(() => _menyimpan = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEdit ? 'Ubah pengalaman Anda' : 'Bagaimana pengalaman Anda?',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.pemesanan.namaDestinasi,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              _pilihanRating(),
              const SizedBox(height: 24),
              const Text(
                'Ceritakan pengalaman Anda *',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _teksController,
                enabled: !_menyimpan,
                minLines: 5,
                maxLines: 8,
                maxLength: 1000,
                decoration: const InputDecoration(
                  hintText:
                      'Bagaimana suasana, fasilitas, dan '
                      'pengalaman Anda selama berkunjung?',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  final teks = value?.trim() ?? '';

                  if (teks.runes.length < 10) {
                    return 'Minimal 10 karakter.';
                  }

                  if (teks.runes.length > 1000) {
                    return 'Maksimal 1.000 karakter.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Dokumentasi Perjalanan (Opsional)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 14),
              if (widget.media.isNotEmpty) ...[
                _mediaLama(),
                ..._mediaTersimpan
                    .where((item) => item.isVideo)
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: VideoDestinasiPreview(
                          key: ValueKey('video_lama_${item.idMedia}'),
                          ambilVideo: () =>
                              widget.provider.ambilVideo(item.idMedia),
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
              ],
              _areaUpload(
                isFoto: true,
                judul: 'Tambahkan Foto',
                keterangan: 'JPG, JPEG, PNG • Maks. 2 MB/foto',
                jumlah: '$_jumlahFoto / 5 foto',
              ),
              if (_foto.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _foto.map((file) {
                    return _previewFoto(file);
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
              _areaUpload(
                isFoto: false,
                judul: 'Tambahkan Video',
                keterangan: 'MP4 • Maks. 20 MB',
                jumlah: _adaVideo ? '1 / 1 video' : '0 / 1 video',
              ),
              if (_video != null) ...[
                const SizedBox(height: 10),
                VideoDestinasiPreview.berkas(
                  key: ObjectKey(_video!),
                  file: _video!,
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(
                    Icons.video_file_outlined,
                    color: AppColors.accent,
                  ),
                  title: Text(_video!.name),
                  trailing: IconButton(
                    onPressed: _menyimpan
                        ? null
                        : () => setState(() => _video = null),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.sageNote,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.muted),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pastikan ulasan sesuai pengalaman Anda. '
                        'Ulasan yang dikirim dapat dilihat oleh '
                        'wisatawan lain.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _menyimpan || _memilihBerkas ? null : _simpan,
                icon: _menyimpan
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_isEdit ? Icons.save_outlined : Icons.send_outlined),
                label: Text(
                  _menyimpan
                      ? 'Menyimpan...'
                      : _isEdit
                      ? 'Simpan Perubahan'
                      : 'Kirim Ulasan',
                ),
              ),
              if (_isEdit)
                TextButton(
                  onPressed: _menyimpan
                      ? null
                      : () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pilihanRating() {
    return Column(
      children: [
        const Text(
          'Berikan Penilaian *',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          children: List.generate(5, (index) {
            final nilai = index + 1;

            return IconButton(
              tooltip: '$nilai bintang',
              onPressed: _menyimpan
                  ? null
                  : () => setState(() => _rating = nilai),
              icon: Icon(
                nilai <= _rating
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: nilai <= _rating
                    ? const Color(0xFFD4A437)
                    : Colors.black26,
                size: 34,
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(_labelRating, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }

  Widget _areaUpload({
    required bool isFoto,
    required String judul,
    required String keterangan,
    required String jumlah,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pageBg,
        border: Border.all(color: AppColors.inputBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isFoto ? Icons.photo_library_outlined : Icons.videocam_outlined,
                size: 30,
                color: AppColors.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      keterangan,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(jumlah)),
              OutlinedButton.icon(
                onPressed: _menyimpan || _memilihBerkas
                    ? null
                    : () => _pilihMedia(isFoto: isFoto),
                icon: const Icon(Icons.add),
                label: const Text('Pilih Berkas'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _previewFoto(PlatformFile file) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: FutureBuilder(
            future: file.readAsBytes(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox(
                  width: 90,
                  height: 90,
                  child: Center(child: Icon(Icons.image_outlined)),
                );
              }

              return Image.memory(
                snapshot.data!,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
              );
            },
          ),
        ),
        TextButton(
          onPressed: _menyimpan
              ? null
              : () => setState(() => _foto.remove(file)),
          child: const Text('Hapus'),
        ),
      ],
    );
  }

  Widget _mediaLama() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Media yang sudah tersimpan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ...widget.media.map((media) {
          final akanDihapus = _hapusMedia.contains(media.idMedia);

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: media.isFoto
                ? FutureBuilder(
                    future: widget.provider.ambilFoto(media.idMedia),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Image.memory(
                          snapshot.data!,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        );
                      }

                      return const Icon(Icons.image_outlined);
                    },
                  )
                : const Icon(Icons.video_file_outlined),
            title: Text(media.isFoto ? 'Foto ulasan' : 'Video ulasan'),
            subtitle: Text(
              akanDihapus ? 'Akan dihapus saat disimpan' : 'Media tersimpan',
            ),
            trailing: TextButton(
              onPressed: _menyimpan
                  ? null
                  : () {
                      setState(() {
                        if (akanDihapus) {
                          if (media.isFoto && _jumlahFoto >= 5) {
                            _pesan('Maksimal 5 foto.');
                            return;
                          }

                          if (media.isVideo && _adaVideo) {
                            _pesan('Maksimal 1 video.');
                            return;
                          }

                          _hapusMedia.remove(media.idMedia);
                        } else {
                          _hapusMedia.add(media.idMedia);
                        }
                      });
                    },
              child: Text(akanDihapus ? 'Pulihkan' : 'Hapus'),
            ),
          );
        }),
      ],
    );
  }
}
