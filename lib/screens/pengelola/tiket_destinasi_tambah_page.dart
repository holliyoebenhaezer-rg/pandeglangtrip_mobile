import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/providers/tiket_destinasi_provider.dart';
import 'package:pandeglangtrip_mobile/widgets/media/video_destinasi_preview.dart';
import 'package:pandeglangtrip_mobile/models/tiket_destinasi_model.dart';

class TiketDestinasiTambahPage extends StatefulWidget {
  final TiketDestinasiProvider provider;
  final TiketDestinasiModel? destinasi;
  final String? bagian;

  const TiketDestinasiTambahPage({
    super.key,
    required this.provider,
    this.destinasi,
    this.bagian,
  }) : assert(
         (destinasi == null && bagian == null) ||
             (destinasi != null &&
                 (bagian == 'informasi' || bagian == 'tiket')),
       );

  @override
  State<TiketDestinasiTambahPage> createState() =>
      _TiketDestinasiTambahPageState();
}

class _TiketDestinasiTambahPageState extends State<TiketDestinasiTambahPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  final _formKey = GlobalKey<FormState>();

  final _nama = TextEditingController();
  final _deskripsi = TextEditingController();
  final _alamat = TextEditingController();
  final _fasilitas = TextEditingController();
  final _ketentuanUmum = TextEditingController();
  final _harga = TextEditingController();
  final _ketentuanTiket = TextEditingController();

  // Pilihan kategori mengikuti Blade website.
  static const List<String> _kategoriWebsite = [
    'Pantai',
    'Wisata Alam',
    'Air Terjun',
    'Wisata Budaya',
    'Wisata Religi',
    'Wisata Edukasi',
    'Wisata Rekreasi',
    'Lainnya',
  ];

  late List<String> _daftarKategori;

  String _kategori = '';

  bool _tiketAktif = false;
  bool _saving = false;
  bool _picking = false;

  PlatformFile? _foto;
  PlatformFile? _video;

  int _ukuranFoto = 0;
  int _ukuranVideo = 0;

  Uint8List? _previewFoto;

  Future<Uint8List?>? _fotoLama;

  bool get _sibuk => _saving || _picking;

  bool get _modeUbah => widget.destinasi != null;

  bool get _ubahInformasi => _modeUbah && widget.bagian == 'informasi';

  bool get _ubahTiket => _modeUbah && widget.bagian == 'tiket';

  // Informasi wajib jika destinasi sudah dipublikasikan.
  bool get _wajib => widget.destinasi?.isPublished == true;

  String get _judul {
    if (_ubahInformasi) {
      return 'Ubah Informasi Destinasi';
    }

    if (_ubahTiket) {
      return 'Ubah Pengaturan Tiket';
    }

    return 'Tambah Destinasi';
  }

  @override
  void initState() {
    super.initState();

    _daftarKategori = List<String>.of(_kategoriWebsite);

    final destinasi = widget.destinasi;

    if (destinasi == null) return;

    _nama.text = destinasi.name;

    _kategori = destinasi.kategori ?? '';

    // Mempertahankan kategori lama seperti pada website.
    if (_kategori.isNotEmpty && !_daftarKategori.contains(_kategori)) {
      _daftarKategori.add(_kategori);
    }

    _deskripsi.text = destinasi.description ?? '';
    _alamat.text = destinasi.location ?? '';
    _fasilitas.text = destinasi.fasilitas ?? '';
    _ketentuanUmum.text = destinasi.ketentuanUmum ?? '';
    _harga.text = destinasi.price?.toStringAsFixed(2) ?? '';
    _ketentuanTiket.text = destinasi.ketentuanTiket ?? '';

    _tiketAktif = destinasi.isActive;

    if (_ubahInformasi && destinasi.hasFoto) {
      _fotoLama = _ambilFotoLama(destinasi.id);
    }
  }

  Future<Uint8List?> _ambilFotoLama(int id) async {
    try {
      return await widget.provider.ambilFoto(id);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _alamat.dispose();
    _fasilitas.dispose();
    _ketentuanUmum.dispose();
    _harga.dispose();
    _ketentuanTiket.dispose();
    super.dispose();
  }

  // Menampilkan notifikasi.
  void _pesan(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: forest));
  }

  // Validasi teks sesuai kebutuhan form.
  String? _validasiTeks(
    String? value,
    String label, {
    bool wajib = false,
    int? maksimal,
  }) {
    final teks = value?.trim() ?? '';

    if (wajib && teks.isEmpty) {
      return '$label wajib diisi.';
    }

    if (maksimal != null && teks.length > maksimal) {
      return '$label maksimal $maksimal karakter.';
    }

    return null;
  }

  // Pemilihan foto dan video.
  Future<void> _pilihMedia({required bool isFoto}) async {
    if (_sibuk) return;

    setState(() => _picking = true);

    try {
      final ekstensiValid = isFoto
          ? ['jpg', 'jpeg', 'png', 'webp']
          : ['mp4', 'webm'];

      final maksimalBytes = isFoto ? 5 * 1024 * 1024 : 20 * 1024 * 1024;

      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ekstensiValid,
      );

      if (file == null || !mounted) return;

      final ekstensi = file.name.split('.').last.toLowerCase();

      if (!ekstensiValid.contains(ekstensi)) {
        _pesan('Format berkas tidak sesuai.');
        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      final ukuran = bytes.lengthInBytes;

      if (ukuran > maksimalBytes) {
        _pesan(
          isFoto
              ? 'Ukuran foto maksimal 5 MB.'
              : 'Ukuran video maksimal 20 MB.',
        );
        return;
      }

      if (ukuran <= 0) {
        _pesan('Berkas tidak boleh kosong.');
        return;
      }

      setState(() {
        if (isFoto) {
          _foto = file;
          _ukuranFoto = ukuran;
          _previewFoto = bytes;
        } else {
          _video = file;
          _ukuranVideo = ukuran;
        }
      });
    } catch (_) {
      _pesan('Berkas gagal dipilih.');
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  // Menyimpan Draft atau perubahan destinasi.
  Future<void> _simpan() async {
    if (_sibuk) return;

    if (!_formKey.currentState!.validate()) {
      _pesan('Periksa kembali data destinasi.');
      return;
    }

    // Destinasi yang dipublikasikan wajib memiliki media.
    if (_ubahInformasi && _wajib) {
      final punyaMedia =
          _foto != null ||
          _video != null ||
          widget.destinasi!.hasFoto ||
          widget.destinasi!.hasVideo;

      if (!punyaMedia) {
        _pesan('Destinasi wajib memiliki foto atau video.');
        return;
      }
    }

    setState(() => _saving = true);

    final harga = _harga.text.trim().replaceAll(',', '.');

    final informasi = <String, dynamic>{
      'name': _nama.text.trim(),
      'kategori': _kategori,
      'description': _deskripsi.text.trim(),
      'location': _alamat.text.trim(),
      'fasilitas': _fasilitas.text.trim(),
      'ketentuan_umum': _ketentuanUmum.text.trim(),
    };

    try {
      if (_ubahInformasi) {
        await widget.provider.ubahInformasi(
          id: widget.destinasi!.id,
          data: informasi,
          foto: _foto,
          video: _video,
        );
      } else if (_ubahTiket) {
        await widget.provider.ubahTiket(
          id: widget.destinasi!.id,
          data: {
            'price': harga.isEmpty ? null : harga,
            'ketentuan_tiket': _ketentuanTiket.text.trim(),
            'is_active': _tiketAktif,
          },
        );
      } else {
        await widget.provider.simpanDraft(
          data: {
            ...informasi,
            if (harga.isNotEmpty) 'price': harga,
            'ketentuan_tiket': _ketentuanTiket.text.trim(),
            'is_active': _tiketAktif ? '1' : '0',
          },
          foto: _foto,
          video: _video,
        );
      }

      if (!mounted) return;

      setState(() => _saving = false);

      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      _pesan(e.message);
    } catch (_) {
      _pesan(
        'Penyimpanan destinasi gagal. '
        'Silakan coba kembali.',
      );
    } finally {
      if (mounted && _saving) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sibuk,

      child: Scaffold(
        backgroundColor: ivory,

        appBar: AppBar(
          backgroundColor: forest,
          foregroundColor: gold,
          elevation: 0,

          title: Text(
            _judul,
            style: const TextStyle(color: gold, fontWeight: FontWeight.w700),
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _buildHero(),

                      const SizedBox(height: 22),

                      if (!_ubahTiket) ...[
                        _buildInformasi(),

                        const SizedBox(height: 18),

                        _buildFasilitas(),

                        const SizedBox(height: 18),

                        _buildMedia(),

                        const SizedBox(height: 18),
                      ],

                      if (!_ubahInformasi) ...[
                        _buildTiket(),

                        const SizedBox(height: 18),
                      ],

                      _buildCatatan(),

                      const SizedBox(height: 24),

                      _buildActions(),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Header halaman.
  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3027), Color(0xFF17644E), Color(0xFF208167)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(25),

        border: Border.all(color: gold, width: 0.8),

        boxShadow: const [
          BoxShadow(
            color: Color(0x35103C32),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            _modeUbah
                ? Icons.edit_note_outlined
                : Icons.add_location_alt_outlined,
            color: gold,
            size: 36,
          ),

          const SizedBox(height: 16),

          Text(
            _modeUbah ? _judul : 'Destinasi Baru',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            _modeUbah
                ? widget.destinasi!.name
                : 'Lengkapi informasi destinasi dan tiket wisata.',

            style: const TextStyle(
              color: Color(0xFFD4E6DC),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu bagian form.
  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> children,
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
                width: 43,
                height: 43,

                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [emerald, forest]),

                  borderRadius: BorderRadius.circular(13),

                  border: Border.all(color: gold, width: 0.6),
                ),

                child: Icon(icon, color: gold, size: 23),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    color: forest,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Divider(color: gold, height: 1),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }

  // Dekorasi input konsisten.
  InputDecoration _dekorasi(
    String label,
    IconData icon, {
    String? helperText,
    String? hint,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFDDE5DF)),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helperText,
      helperMaxLines: 3,
      counterText: '',

      labelStyle: const TextStyle(color: muted, fontSize: 12),

      floatingLabelStyle: const TextStyle(
        color: darkGold,
        fontWeight: FontWeight.w600,
      ),

      prefixIcon: Icon(icon, color: emerald, size: 21),

      filled: true,

      fillColor: const Color(0xFFF8FAF6),

      border: border,
      enabledBorder: border,

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: gold, width: 1.5),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),

      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    );
  }

  // Input teks.
  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    int? maxLength,
    bool wajib = false,
    TextInputType? keyboardType,
    String? helperText,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: TextFormField(
        controller: controller,
        enabled: !_sibuk,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboardType,

        validator:
            validator ??
            (value) =>
                _validasiTeks(value, label, wajib: wajib, maksimal: maxLength),

        style: const TextStyle(color: forest, fontSize: 14),

        decoration: _dekorasi(
          wajib ? '$label *' : label,
          icon,
          helperText: helperText,
          hint: hint,
        ),
      ),
    );
  }

  // Informasi destinasi.
  Widget _buildInformasi() {
    return _section(
      title: 'Informasi Destinasi',
      icon: Icons.map_outlined,

      children: [
        _field(
          controller: _nama,
          label: 'Nama Destinasi',
          icon: Icons.location_on_outlined,
          wajib: true,
          maxLength: 255,
          hint: 'Contoh: Pantai Carita',
        ),

        _buildKategori(),

        _field(
          controller: _deskripsi,
          label: 'Deskripsi Destinasi',
          icon: Icons.description_outlined,
          wajib: _wajib,
          maxLines: 4,
        ),

        _field(
          controller: _alamat,
          label: 'Alamat Destinasi',
          icon: Icons.place_outlined,
          wajib: _wajib,
          maxLength: 255,
          maxLines: 3,
        ),
      ],
    );
  }

  // Dropdown kategori sesuai website.
  Widget _buildKategori() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: DropdownButtonFormField<String>(
        initialValue: _kategori,

        isExpanded: true,

        dropdownColor: Colors.white,

        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: emerald),

        style: const TextStyle(color: forest, fontSize: 14),

        decoration: _dekorasi(
          _wajib ? 'Kategori Destinasi *' : 'Kategori Destinasi',
          Icons.category_outlined,
        ),

        items: [
          const DropdownMenuItem<String>(
            value: '',
            child: Text('Pilih kategori'),
          ),

          ..._daftarKategori.map(
            (kategori) => DropdownMenuItem<String>(
              value: kategori,
              child: Text(kategori),
            ),
          ),
        ],

        onChanged: _sibuk
            ? null
            : (value) {
                setState(() {
                  _kategori = value ?? '';
                });
              },

        validator: (value) {
          if (_wajib && (value ?? '').isEmpty) {
            return 'Kategori destinasi wajib dipilih.';
          }

          if ((value?.length ?? 0) > 100) {
            return 'Kategori maksimal 100 karakter.';
          }

          return null;
        },
      ),
    );
  }

  // Fasilitas dan ketentuan umum.
  Widget _buildFasilitas() {
    return _section(
      title: 'Fasilitas dan Ketentuan Umum',
      icon: Icons.apartment_outlined,

      children: [
        _field(
          controller: _fasilitas,
          label: 'Fasilitas Destinasi',
          icon: Icons.apartment_outlined,
          wajib: _wajib,
          maxLines: 4,
          helperText: 'Tuliskan fasilitas yang tersedia di lokasi wisata.',
        ),

        _field(
          controller: _ketentuanUmum,
          label: 'Ketentuan Umum',
          icon: Icons.rule_outlined,
          wajib: _wajib,
          maxLines: 4,
        ),
      ],
    );
  }

  // Media destinasi.
  Widget _buildMedia() {
    final punyaFotoLama = widget.destinasi?.hasFoto == true;

    final punyaVideoLama = widget.destinasi?.hasVideo == true;

    return _section(
      title: 'Media Destinasi',
      icon: Icons.perm_media_outlined,

      children: [
        if (_ubahInformasi && (punyaFotoLama || punyaVideoLama)) ...[
          const Text(
            'Media yang sudah tersimpan akan dipertahankan '
            'jika tidak diganti dengan berkas baru.',

            style: TextStyle(color: emerald, fontSize: 12, height: 1.5),
          ),

          const SizedBox(height: 16),
        ],

        _mediaTile(
          title: 'Foto Destinasi',
          subtitle: punyaFotoLama
              ? 'Foto tersimpan. Pilih untuk mengganti.'
              : 'JPG, JPEG, PNG, WEBP. Maks. 5 MB',
          icon: Icons.image_outlined,
          file: _foto,
          ukuran: _ukuranFoto,
          tersimpan: punyaFotoLama,

          onTap: () => _pilihMedia(isFoto: true),

          onRemove: () {
            setState(() {
              _foto = null;
              _ukuranFoto = 0;
              _previewFoto = null;
            });
          },
        ),

        if (_previewFoto != null)
          _tampilkanFoto(_previewFoto!)
        else if (_fotoLama != null)
          FutureBuilder<Uint8List?>(
            future: _fotoLama,

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(18),

                  child: Center(
                    child: CircularProgressIndicator(color: emerald),
                  ),
                );
              }

              if (snapshot.hasData) {
                return _tampilkanFoto(snapshot.data!);
              }

              return const Padding(
                padding: EdgeInsets.only(top: 10),

                child: Text(
                  'Foto tersimpan, tetapi pratinjau gagal dimuat.',

                  style: TextStyle(color: muted, fontSize: 12),
                ),
              );
            },
          ),

        const SizedBox(height: 15),

        _mediaTile(
          title: 'Video Destinasi',
          subtitle: punyaVideoLama
              ? 'Video tersimpan. Pilih untuk mengganti.'
              : 'MP4 atau WEBM. Maks. 20 MB',
          icon: Icons.videocam_outlined,
          file: _video,
          ukuran: _ukuranVideo,
          tersimpan: punyaVideoLama,

          onTap: () => _pilihMedia(isFoto: false),

          onRemove: () {
            setState(() {
              _video = null;
              _ukuranVideo = 0;
            });
          },
        ),

        if (_video != null) ...[
          const SizedBox(height: 12),
          VideoDestinasiPreview.berkas(key: ObjectKey(_video!), file: _video!),
        ] else if (punyaVideoLama) ...[
          const SizedBox(height: 12),
          VideoDestinasiPreview.tersimpan(
            key: ValueKey(widget.destinasi!.id),
            provider: widget.provider,
            id: widget.destinasi!.id,
          ),
        ],

        const SizedBox(height: 12),

        const Text(
          'Unggah foto atau video untuk memenuhi '
          'persyaratan publikasi.',

          style: TextStyle(color: muted, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  Widget _tampilkanFoto(Uint8List bytes) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),

        child: Image.memory(
          bytes,
          height: 190,
          width: double.infinity,
          fit: BoxFit.cover,

          errorBuilder: (_, error, stackTrace) {
            return const Padding(
              padding: EdgeInsets.all(20),

              child: Center(child: Text('Pratinjau foto tidak tersedia.')),
            );
          },
        ),
      ),
    );
  }

  Widget _mediaTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required PlatformFile? file,
    required int ukuran,
    required bool tersimpan,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F3),

        borderRadius: BorderRadius.circular(17),

        border: Border.all(
          color: file != null ? gold : const Color(0xFFDDE5DF),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: forest,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(
              file != null || tersimpan ? Icons.check_circle_outline : icon,

              color: gold,
              size: 23,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  file?.name ?? subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: muted,
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),

                if (file != null)
                  Text(
                    '${(ukuran / 1024).toStringAsFixed(1)} KB',

                    style: const TextStyle(color: emerald, fontSize: 10),
                  ),
              ],
            ),
          ),

          if (file != null)
            IconButton(
              tooltip: 'Batalkan pilihan file',

              onPressed: _sibuk ? null : onRemove,

              icon: const Icon(Icons.close_rounded, color: muted, size: 18),
            ),

          TextButton(
            onPressed: _sibuk ? null : onTap,

            style: TextButton.styleFrom(
              foregroundColor: darkGold,
              backgroundColor: const Color(0xFFF5ECD5),
            ),

            child: Text(
              file != null || tersimpan ? 'Ubah' : 'Pilih',

              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // Informasi dan pengaturan tiket.
  Widget _buildTiket() {
    return _section(
      title: 'Informasi Tiket',
      icon: Icons.confirmation_number_outlined,

      children: [
        _field(
          controller: _harga,
          label: 'Harga Tiket (Rp)',
          icon: Icons.payments_outlined,
          wajib: _wajib,

          keyboardType: const TextInputType.numberWithOptions(decimal: true),

          helperText:
              'Harga untuk satu tiket masuk. '
              'Masukkan angka tanpa pemisah ribuan.',

          validator: (value) {
            final harga = (value ?? '').trim().replaceAll(',', '.');

            if (harga.isEmpty) {
              return _wajib ? 'Harga tiket wajib diisi.' : null;
            }

            if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(harga)) {
              return 'Harga tiket tidak valid.';
            }

            final angka = double.tryParse(harga);

            if (angka == null ||
                !angka.isFinite ||
                angka < 0 ||
                angka > 9999999999.99) {
              return 'Harga berada di luar batas.';
            }

            return null;
          },
        ),

        _buildStatusTiket(),

        _field(
          controller: _ketentuanTiket,
          label: 'Ketentuan Tiket',
          icon: Icons.assignment_outlined,
          wajib: _wajib,
          maxLines: 4,
        ),
      ],
    );
  }

  // Dropdown status tiket mengikuti website.
  Widget _buildStatusTiket() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: DropdownButtonFormField<bool>(
        initialValue: _tiketAktif,

        isExpanded: true,

        dropdownColor: Colors.white,

        decoration: _dekorasi(
          _ubahTiket ? 'Status Tiket *' : 'Status Tiket',
          Icons.confirmation_number_outlined,
        ),

        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: emerald),

        items: [
          if (_modeUbah) ...[
            const DropdownMenuItem(value: true, child: Text('Aktif')),

            const DropdownMenuItem(value: false, child: Text('Nonaktif')),
          ] else ...[
            const DropdownMenuItem(value: false, child: Text('Nonaktif')),

            const DropdownMenuItem(value: true, child: Text('Aktif')),
          ],
        ],

        onChanged: _sibuk
            ? null
            : (value) {
                setState(() {
                  _tiketAktif = value ?? false;
                });
              },

        validator: (value) {
          if (value == null) {
            return 'Status tiket wajib dipilih.';
          }

          if (_wajib && !value) {
            return 'Nonaktifkan publikasi destinasi terlebih dahulu.';
          }

          return null;
        },
      ),
    );
  }

  // Catatan sesuai mode form.
  Widget _buildCatatan() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: sage,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: gold, width: 0.7),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline, color: darkGold, size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              !_modeUbah
                  ? 'Nama destinasi wajib diisi untuk '
                        'menyimpan Draft. Informasi lainnya '
                        'dapat dilengkapi kemudian.'
                  : _wajib
                  ? 'Destinasi telah dipublikasikan. '
                        'Informasi wajib harus tetap lengkap.'
                  : 'Perubahan dapat disimpan tanpa '
                        'mempublikasikan destinasi.',

              style: const TextStyle(
                color: darkGold,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tombol batal dan simpan.
  Widget _buildActions() {
    return Row(
      children: [
        OutlinedButton(
          onPressed: _sibuk ? null : () => Navigator.of(context).pop(),

          style: OutlinedButton.styleFrom(
            foregroundColor: forest,
            side: const BorderSide(color: gold),

            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),

          child: const Text('Batal'),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: FilledButton.icon(
            onPressed: _sibuk ? null : _simpan,

            style: FilledButton.styleFrom(
              backgroundColor: forest,
              foregroundColor: gold,

              padding: const EdgeInsets.symmetric(vertical: 18),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),

            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,

                    child: CircularProgressIndicator(
                      color: gold,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.save_outlined),

            label: Text(
              _saving
                  ? 'Menyimpan...'
                  : _picking
                  ? 'Memilih berkas...'
                  : _modeUbah
                  ? 'Simpan Perubahan'
                  : 'Simpan Draft',

              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
