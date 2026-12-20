import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/providers/registrasi_pengelola_provider.dart';

/// Halaman registrasi pengelola.
///
/// Halaman ini membuat Provider khusus untuk proses registrasi.
/// Kode login dan fitur teman tidak diganti.
class RegistrasiPengelolaPage extends StatelessWidget {
  const RegistrasiPengelolaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegistrasiPengelolaProvider(),
      child: const _RegistrasiPengelolaView(),
    );
  }
}

class _RegistrasiPengelolaView extends StatefulWidget {
  const _RegistrasiPengelolaView();

  @override
  State<_RegistrasiPengelolaView> createState() =>
      _RegistrasiPengelolaViewState();
}

class _RegistrasiPengelolaViewState extends State<_RegistrasiPengelolaView> {
  final GlobalKey<FormState> _formPribadiKey = GlobalKey<FormState>();

  static const String _temaKey = 'registrasi_pengelola_dark_mode';

  static const Color _hijauUtama = Color(0xFF116B54);
  static const Color _hijauGelap = Color(0xFF123C32);
  static const Color _hijauMuda = Color(0xFFE5F1E9);
  static const Color _emas = Color(0xFFD5B777);
  static const Color _krem = Color(0xFFF8F7F0);

  bool _darkMode = false;
  bool _sembunyikanPassword = true;
  bool _sembunyikanKonfirmasi = true;

  @override
  void initState() {
    super.initState();
    _muatTema();
  }

  Future<void> _muatTema() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final tersimpan = preferences.getBool(_temaKey) ?? false;

      if (!mounted) return;

      setState(() {
        _darkMode = tersimpan;
      });
    } catch (_) {
      // Jika pengaturan belum dapat dibaca, gunakan tema terang.
    }
  }

  Future<void> _gantiTema() async {
    final temaBaru = !_darkMode;

    setState(() {
      _darkMode = temaBaru;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_temaKey, temaBaru);
    } catch (_) {
      if (!mounted) return;

      _tampilkanPesan(
        'Tema berubah, tetapi pengaturannya belum dapat disimpan.',
      );
    }
  }

  Color get _warnaLatar => _darkMode ? const Color(0xFF101E19) : _krem;

  Color get _warnaKartu => _darkMode ? const Color(0xFF1C3028) : Colors.white;

  Color get _warnaInput =>
      _darkMode ? const Color(0xFF233A30) : const Color(0xFFFBFCF9);

  Color get _warnaTeks => _darkMode ? const Color(0xFFF7F4E9) : _hijauGelap;

  Color get _warnaTeksPendukung =>
      _darkMode ? const Color(0xFFB9C9BE) : const Color(0xFF718078);

  Color get _warnaGaris =>
      _darkMode ? const Color(0xFF415B4D) : const Color(0xFFE0E9E1);

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
      );
  }

  Future<PlatformFile?> _pilihBerkas({
    required List<String> ekstensi,
    required int maksimalBytes,
    required String namaBerkas,
  }) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ekstensi,
      );

      if (file == null) return null;

      final ukuran = await file.length();

      if (!mounted) return null;

      if (ukuran == null) {
        _tampilkanPesan(
          'Ukuran $namaBerkas tidak dapat diperiksa. Pilih ulang berkas.',
        );
        return null;
      }

      if (ukuran > maksimalBytes) {
        _tampilkanPesan('Ukuran $namaBerkas melebihi batas yang ditentukan.');
        return null;
      }

      return file;
    } catch (_) {
      if (!mounted) return null;

      _tampilkanPesan('Berkas tidak dapat dipilih. Silakan coba kembali.');
      return null;
    }
  }

  Future<void> _pilihFotoProfil() async {
    final file = await _pilihBerkas(
      ekstensi: ['jpg', 'jpeg', 'png'],
      maksimalBytes: 2 * 1024 * 1024,
      namaBerkas: 'foto profil',
    );

    if (!mounted || file == null) return;

    context.read<RegistrasiPengelolaProvider>().ubahFotoProfil(file);
  }

  Future<void> _pilihFotoKtp() async {
    final file = await _pilihBerkas(
      ekstensi: ['jpg', 'jpeg', 'png'],
      maksimalBytes: 3 * 1024 * 1024,
      namaBerkas: 'foto KTP',
    );

    if (!mounted || file == null) return;

    context.read<RegistrasiPengelolaProvider>().ubahFotoKtp(file);
  }

  Future<void> _pilihSuratKewenangan() async {
    final file = await _pilihBerkas(
      ekstensi: ['pdf', 'jpg', 'jpeg', 'png'],
      maksimalBytes: 5 * 1024 * 1024,
      namaBerkas: 'surat kewenangan',
    );

    if (!mounted || file == null) return;

    context.read<RegistrasiPengelolaProvider>().ubahSuratKewenangan(file);
  }

  void _lanjutTahap() {
    final registrasi = context.read<RegistrasiPengelolaProvider>();

    if (registrasi.tahap == 0) {
      final formulirValid = _formPribadiKey.currentState?.validate() ?? false;

      if (!formulirValid) {
        _tampilkanPesan('Periksa kembali data pribadi yang kamu isi.');
        return;
      }

      if (registrasi.fotoProfil == null) {
        _tampilkanPesan('Foto profil wajib diunggah.');
        return;
      }
    }

    if (registrasi.tahap == 1) {
      if (registrasi.fotoKtp == null) {
        _tampilkanPesan('Foto KTP wajib diunggah.');
        return;
      }

      if (registrasi.suratKewenangan == null) {
        _tampilkanPesan('Surat kewenangan wajib diunggah.');
        return;
      }
    }

    registrasi.lanjutTahap();
  }

  void _kembali() {
    final registrasi = context.read<RegistrasiPengelolaProvider>();

    if (registrasi.sedangMengirim) return;

    if (registrasi.tahap > 0 && registrasi.tahap < 3) {
      registrasi.kembaliTahap();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  String _pesanDariServer(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final pesan = <String>[];

        for (final nilai in errors.values) {
          if (nilai is List && nilai.isNotEmpty) {
            pesan.add(nilai.first.toString());
          } else if (nilai != null) {
            pesan.add(nilai.toString());
          }
        }

        if (pesan.isNotEmpty) {
          return pesan.take(2).join('\n');
        }
      }

      final message = data['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    return 'Pendaftaran gagal. Periksa kembali data dan coba lagi.';
  }

  Future<void> _kirimPendaftaran() async {
    final registrasi = context.read<RegistrasiPengelolaProvider>();

    if (registrasi.sedangMengirim) return;

    if (!registrasi.semuaPersetujuan) {
      _tampilkanPesan('Setujui seluruh pernyataan sebelum melanjutkan.');
      return;
    }

    final fotoProfil = registrasi.fotoProfil;
    final fotoKtp = registrasi.fotoKtp;
    final surat = registrasi.suratKewenangan;

    if (fotoProfil == null || fotoKtp == null || surat == null) {
      _tampilkanPesan('Lengkapi foto profil, foto KTP, dan surat kewenangan.');
      return;
    }

    final apiService = context.read<ApiService>();
    final baseUrl = apiService.currentBaseUrl.replaceFirst(RegExp(r'/+$'), '');

    registrasi.mulaiMengirim();

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

      final formulir = FormData.fromMap({
        'nama_lengkap': registrasi.namaLengkap.trim(),
        'email': registrasi.email.trim(),
        'password': registrasi.password,
        'password_confirmation': registrasi.konfirmasiPassword,
        'no_wa_utama': registrasi.noWhatsApp.trim(),
        'no_kontak_alternatif': registrasi.kontakAlternatif.trim(),
        'alamat_domisili': registrasi.alamatDomisili.trim(),
        'persetujuan_1': registrasi.persetujuan1 ? '1' : '0',
        'persetujuan_2': registrasi.persetujuan2 ? '1' : '0',
        'persetujuan_3': registrasi.persetujuan3 ? '1' : '0',

        'foto_profil': MultipartFile.fromBytes(
          await fotoProfil.readAsBytes(),
          filename: fotoProfil.name,
        ),
        'foto_ktp': MultipartFile.fromBytes(
          await fotoKtp.readAsBytes(),
          filename: fotoKtp.name,
        ),
        'surat_kewenangan': MultipartFile.fromBytes(
          await surat.readAsBytes(),
          filename: surat.name,
        ),
      });

      final respons = await dio.post('/register/pengelola', data: formulir);

      if (!mounted) return;

      if (respons.statusCode == 200 || respons.statusCode == 201) {
        registrasi.pengirimanBerhasil();
      } else {
        final pesan = _pesanDariServer(respons.data);
        registrasi.pengirimanGagal(pesan);
        _tampilkanPesan(pesan);
      }
    } on DioException catch (error) {
      if (!mounted) return;

      final pesan = error.response != null
          ? _pesanDariServer(error.response?.data)
          : 'Server tidak dapat dihubungi. Periksa koneksi dan status '
                'pendaftaran sebelum mencoba kembali.';

      registrasi.pengirimanGagal(pesan);
      _tampilkanPesan(pesan);
    } catch (_) {
      if (!mounted) return;

      const pesan =
          'Pendaftaran belum dapat diproses. Periksa koneksi dan berkas.';

      registrasi.pengirimanGagal(pesan);
      _tampilkanPesan(pesan);
    }
  }

  InputDecoration _dekorasiInput({
    required String label,
    required String petunjuk,
    required IconData ikon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: petunjuk,

      labelStyle: TextStyle(
        color: _warnaTeksPendukung,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),

      floatingLabelStyle: TextStyle(
        color: _darkMode ? const Color(0xFFE7C873) : const Color(0xFF927022),
        fontWeight: FontWeight.w700,
      ),

      hintStyle: TextStyle(
        color: _warnaTeksPendukung.withValues(alpha: 0.75),
        fontSize: 13,
      ),

      prefixIcon: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _darkMode
                ? const [Color(0xFF285B49), Color(0xFF173C30)]
                : const [Color(0xFFE8F5EC), Color(0xFFCDE8D7)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _emas.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: _hijauUtama.withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(ikon, color: _darkMode ? _emas : _hijauUtama, size: 21),
      ),

      prefixIconConstraints: const BoxConstraints(minWidth: 58, minHeight: 58),

      suffixIcon: suffix,

      filled: true,
      fillColor: _warnaInput,

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _warnaGaris),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _warnaGaris, width: 1.1),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 1.8),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFD9534F)),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFD9534F), width: 2),
      ),
    );
  }

  Widget _field({
    required String nilaiAwal,
    required String label,
    required String petunjuk,
    required IconData ikon,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffix,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: nilaiAwal,
        onChanged: onChanged,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        style: TextStyle(color: _warnaTeks),
        decoration: _dekorasiInput(
          label: label,
          petunjuk: petunjuk,
          ikon: ikon,
          suffix: suffix,
        ),
      ),
    );
  }

  Widget _judulBagian(String judul, String deskripsi) {
    IconData ikon = Icons.person_outline_rounded;

    if (judul.toLowerCase().contains('dokumen')) {
      ikon = Icons.folder_open_rounded;
    } else if (judul.toLowerCase().contains('konfirmasi')) {
      ikon = Icons.fact_check_outlined;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF26936E),
                    Color(0xFF064E3B),
                    Color(0xFF033C2C),
                  ],
                ),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: const Color(0xFFD4AF37), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Icon(ikon, color: const Color(0xFFF2D88A), size: 30),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                judul,
                style: TextStyle(
                  color: _warnaTeks,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  letterSpacing: -0.6,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          deskripsi,
          style: TextStyle(
            color: _warnaTeksPendukung,
            fontSize: 13.5,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          height: 2,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFD4AF37),
                const Color(0xFFD4AF37).withValues(alpha: 0.25),
                Colors.transparent,
              ],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _indikatorTahap(int tahap) {
    const judul = ['Data Pribadi', 'Dokumen', 'Konfirmasi'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(judul.length, (index) {
          final aktif = index == tahap;
          final selesai = index < tahap;
          final terpilih = aktif || selesai;

          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: index == 0
                              ? Colors.transparent
                              : terpilih
                              ? _emas
                              : _warnaGaris,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: terpilih
                              ? const [
                                  Color(0xFF26936E),
                                  Color(0xFF064E3B),
                                  Color(0xFF033A2B),
                                ]
                              : _darkMode
                              ? const [Color(0xFF30483D), Color(0xFF20382E)]
                              : const [Color(0xFFFFFFFF), Color(0xFFE5EBE5)],
                        ),

                        border: Border.all(
                          color: terpilih ? _emas : _warnaGaris,
                          width: aktif ? 2.5 : 1.2,
                        ),

                        boxShadow: [
                          if (terpilih)
                            BoxShadow(
                              color: const Color(0xFF064E3B)
                                  .withValues(alpha: 0.30),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),

                          if (aktif)
                            BoxShadow(
                              color: _emas.withValues(alpha: 0.25),
                              blurRadius: 12,
                              spreadRadius: 3,
                            ),
                        ],
                      ),

                      child: selesai
                          ? const Icon(
                              Icons.check_rounded,
                              color: Color(0xFFF2D88A),
                              size: 25,
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: aktif
                                    ? const Color(0xFFF2D88A)
                                    : _warnaTeksPendukung,
                              ),
                            ),
                    ),

                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: index == judul.length - 1
                              ? Colors.transparent
                              : selesai
                              ? _emas
                              : _warnaGaris,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  judul[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
                    color: terpilih
                        ? (_darkMode ? _emas : _hijauUtama)
                        : _warnaTeksPendukung,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _kartuUnggah({
    required String judul,
    required String keterangan,
    required PlatformFile? file,
    required VoidCallback onTap,
    required bool disabled,
  }) {
    final sudahDipilih = file != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _darkMode
                ? const [Color(0xFF23483A), Color(0xFF142F26)]
                : const [Color(0xFFFFFFFF), Color(0xFFEDF6EE)],
          ),
          borderRadius: BorderRadius.circular(20),

          border: Border.all(
            color: sudahDipilih ? _emas : _warnaGaris,
            width: sudahDipilih ? 1.6 : 1.1,
          ),

          boxShadow: [
            BoxShadow(
              color: const Color(0xFF064E3B)
                  .withValues(alpha: _darkMode ? 0.25 : 0.10),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),

          child: InkWell(
            onTap: disabled ? null : onTap,
            borderRadius: BorderRadius.circular(20),

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF26936E),
                          Color(0xFF064E3B),
                          Color(0xFF033C2C),
                        ],
                      ),

                      borderRadius: BorderRadius.circular(16),

                      border: Border.all(color: _emas, width: 1),

                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF064E3B)
                              .withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),

                    child: Icon(
                      sudahDipilih
                          ? Icons.check_circle_outline_rounded
                          : Icons.cloud_upload_outlined,
                      color: const Color(0xFFF2D88A),
                      size: 27,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          judul,
                          style: TextStyle(
                            color: _warnaTeks,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          file?.name ?? keterangan,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: _warnaTeksPendukung,
                            fontSize: 11.5,
                            height: 1.5,
                          ),
                        ),

                        if (sudahDipilih) ...[
                          const SizedBox(height: 5),

                          Text(
                            'File dipilih',
                            style: TextStyle(
                              color: _darkMode ? _emas : _hijauUtama,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF2E3B5), Color(0xFFD4AF37)],
                      ),

                      borderRadius: BorderRadius.circular(10),

                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD4AF37)
                              .withValues(alpha: 0.20),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),

                    child: Text(
                      sudahDipilih ? 'Ubah' : 'Pilih',
                      style: const TextStyle(
                        color: Color(0xFF44340D),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tahapDataPribadi(RegistrasiPengelolaProvider registrasi) {
    return Form(
      key: _formPribadiKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _judulBagian(
            'Data Pribadi',
            'Lengkapi data diri untuk membuat akun pengelola.',
          ),
          _field(
            nilaiAwal: registrasi.namaLengkap,
            label: 'Nama lengkap',
            petunjuk: 'Masukkan nama lengkap',
            ikon: Icons.person_outline_rounded,
            onChanged: registrasi.ubahNamaLengkap,
            validator: (value) {
              final nama = value?.trim() ?? '';
              if (nama.isEmpty) return 'Nama lengkap wajib diisi.';
              if (nama.length > 150) return 'Nama maksimal 150 karakter.';
              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.email,
            label: 'Email',
            petunjuk: 'nama@email.com',
            ikon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            onChanged: registrasi.ubahEmail,
            validator: (value) {
              final email = value?.trim() ?? '';

              if (email.isEmpty) return 'Email wajib diisi.';

              final formatEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

              if (!formatEmail.hasMatch(email)) {
                return 'Format email belum sesuai.';
              }

              if (email.length > 150) {
                return 'Email maksimal 150 karakter.';
              }

              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.password,
            label: 'Password',
            petunjuk: 'Buat password',
            ikon: Icons.lock_outline_rounded,
            obscureText: _sembunyikanPassword,
            onChanged: registrasi.ubahPassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  _sembunyikanPassword = !_sembunyikanPassword;
                });
              },
              icon: Icon(
                _sembunyikanPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _warnaTeksPendukung,
              ),
            ),
            validator: (value) {
              final password = value ?? '';

              if (password.isEmpty) return 'Password wajib diisi.';
              if (password.length < 8) return 'Password minimal 8 karakter.';

              if (utf8.encode(password).length > 72) {
                return 'Ukuran password maksimal 72 byte.';
              }

              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.konfirmasiPassword,
            label: 'Konfirmasi password',
            petunjuk: 'Ulangi password',
            ikon: Icons.lock_reset_rounded,
            obscureText: _sembunyikanKonfirmasi,
            onChanged: registrasi.ubahKonfirmasiPassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  _sembunyikanKonfirmasi = !_sembunyikanKonfirmasi;
                });
              },
              icon: Icon(
                _sembunyikanKonfirmasi
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _warnaTeksPendukung,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Konfirmasi password wajib diisi.';
              }

              if (value != registrasi.password) {
                return 'Konfirmasi password tidak sama.';
              }

              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.noWhatsApp,
            label: 'Nomor WhatsApp utama',
            petunjuk: 'Masukkan nomor WhatsApp',
            ikon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            onChanged: registrasi.ubahNoWhatsApp,
            validator: (value) {
              final nomor = value?.trim() ?? '';

              if (!RegExp(r'^[0-9]{10,15}$').hasMatch(nomor)) {
                return 'Masukkan nomor 10–15 digit.';
              }

              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.kontakAlternatif,
            label: 'Nomor kontak alternatif',
            petunjuk: 'Masukkan nomor alternatif',
            ikon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            onChanged: registrasi.ubahKontakAlternatif,
            validator: (value) {
              final nomor = value?.trim() ?? '';

              if (!RegExp(r'^[0-9]{10,15}$').hasMatch(nomor)) {
                return 'Masukkan nomor 10–15 digit.';
              }

              if (nomor == registrasi.noWhatsApp.trim()) {
                return 'Nomor alternatif harus berbeda.';
              }

              return null;
            },
          ),
          _field(
            nilaiAwal: registrasi.alamatDomisili,
            label: 'Alamat domisili',
            petunjuk: 'Masukkan alamat domisili',
            ikon: Icons.location_on_outlined,
            onChanged: registrasi.ubahAlamatDomisili,
            maxLines: 2,
            validator: (value) {
              final alamat = value?.trim() ?? '';

              if (alamat.isEmpty) return 'Alamat domisili wajib diisi.';
              if (alamat.length > 1000) {
                return 'Alamat maksimal 1.000 karakter.';
              }

              return null;
            },
          ),
          _kartuUnggah(
            judul: 'Foto profil',
            keterangan: 'JPG atau PNG, maksimal 2 MB',
            file: registrasi.fotoProfil,
            onTap: _pilihFotoProfil,
            disabled: registrasi.sedangMengirim,
          ),
        ],
      ),
    );
  }

  Widget _tahapDokumen(RegistrasiPengelolaProvider registrasi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _judulBagian(
          'Dokumen Pengelola',
          'Unggah dokumen identitas dan surat kewenangan.',
        ),
        _kartuUnggah(
          judul: 'Foto KTP',
          keterangan: 'JPG atau PNG, maksimal 3 MB',
          file: registrasi.fotoKtp,
          onTap: _pilihFotoKtp,
          disabled: registrasi.sedangMengirim,
        ),
        _kartuUnggah(
          judul: 'Surat kewenangan',
          keterangan: 'PDF, JPG, atau PNG, maksimal 5 MB',
          file: registrasi.suratKewenangan,
          onTap: _pilihSuratKewenangan,
          disabled: registrasi.sedangMengirim,
        ),
      ],
    );
  }

  Widget _barisRingkasan(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: _warnaTeksPendukung, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: TextStyle(
                color: _warnaTeks,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuRingkasan({
    required String judul,
    required VoidCallback onUbah,
    required List<Widget> isi,
  }) {
    final dokumen = judul.toLowerCase().contains('dokumen');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(
        color: _warnaInput,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: _emas.withValues(alpha: 0.35), width: 1.2),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B)
                .withValues(alpha: _darkMode ? 0.30 : 0.10),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header kartu ringkasan.
          Container(
            padding: const EdgeInsets.all(15),

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF218C67),
                  Color(0xFF064E3B),
                  Color(0xFF033C2C),
                ],
              ),

              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),

              border: Border(
                bottom: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
              ),
            ),

            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),

                    borderRadius: BorderRadius.circular(12),

                    border: Border.all(color: _emas.withValues(alpha: 0.50)),
                  ),

                  child: Icon(
                    dokumen ? Icons.folder_open_rounded : Icons.badge_outlined,
                    color: const Color(0xFFF2D88A),
                    size: 23,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    judul,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: onUbah,

                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF2E3B5),
                    foregroundColor: const Color(0xFF44340D),

                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 14),

                      SizedBox(width: 5),

                      Text(
                        'Ubah',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Isi data sebelumnya.
          Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: isi,
            ),
          ),
        ],
      ),
    );
  }

  Widget _persetujuan({
    required bool value,
    required String text,
    required ValueChanged<bool?> onChanged,
    required bool disabled,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: value
            ? (_darkMode ? const Color(0xFF254838) : const Color(0xFFEAF5EC))
            : _warnaInput,

        borderRadius: BorderRadius.circular(15),

        border: Border.all(
          color: value ? _emas : _warnaGaris,
          width: value ? 1.3 : 1,
        ),

        boxShadow: [
          if (value)
            BoxShadow(
              color: _hijauUtama.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
        ],
      ),

      child: CheckboxListTile(
        value: value,

        onChanged: disabled ? null : onChanged,

        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),

        controlAffinity: ListTileControlAffinity.leading,

        activeColor: _darkMode ? _emas : _hijauUtama,

        checkColor: _darkMode ? const Color(0xFF103D2E) : Colors.white,

        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

        title: Text(
          text,
          style: TextStyle(
            color: _warnaTeks,
            fontSize: 12.5,
            height: 1.6,
            fontWeight: value ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _tahapKonfirmasi(RegistrasiPengelolaProvider registrasi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _judulBagian(
          'Konfirmasi Pendaftaran',
          'Periksa kembali data dan dokumen sebelum dikirim.',
        ),
        _kartuRingkasan(
          judul: 'Data Pribadi',
          onUbah: () => registrasi.bukaTahapSebelumnya(0),
          isi: [
            _barisRingkasan('Nama', registrasi.namaLengkap),
            _barisRingkasan('Email', registrasi.email),
            _barisRingkasan('WhatsApp', registrasi.noWhatsApp),
            _barisRingkasan('Kontak alternatif', registrasi.kontakAlternatif),
            _barisRingkasan('Alamat', registrasi.alamatDomisili),
            _barisRingkasan('Foto profil', registrasi.fotoProfil?.name ?? '-'),
          ],
        ),
        _kartuRingkasan(
          judul: 'Dokumen',
          onUbah: () => registrasi.bukaTahapSebelumnya(1),
          isi: [
            _barisRingkasan('Foto KTP', registrasi.fotoKtp?.name ?? '-'),
            _barisRingkasan(
              'Surat kewenangan',
              registrasi.suratKewenangan?.name ?? '-',
            ),
          ],
        ),
        _persetujuan(
          value: registrasi.persetujuan1,
          text:
              'Saya menyatakan bahwa data yang diisi benar dan dapat '
              'dipertanggungjawabkan.',
          disabled: registrasi.sedangMengirim,
          onChanged: (value) => registrasi.ubahPersetujuan1(value ?? false),
        ),
        _persetujuan(
          value: registrasi.persetujuan2,
          text:
              'Saya menyetujui ketentuan pengelolaan destinasi '
              'di PandeglangTrip.',
          disabled: registrasi.sedangMengirim,
          onChanged: (value) => registrasi.ubahPersetujuan2(value ?? false),
        ),
        _persetujuan(
          value: registrasi.persetujuan3,
          text:
              'Saya bersedia menerima informasi terkait pengelolaan '
              'destinasi dan kebijakan sistem.',
          disabled: registrasi.sedangMengirim,
          onChanged: (value) => registrasi.ubahPersetujuan3(value ?? false),
        ),
      ],
    );
  }

  Widget _tombolNavigasi(RegistrasiPengelolaProvider registrasi) {
    final String teksUtama;

    if (registrasi.tahap == 0) {
      teksUtama = 'Lanjut ke Dokumen';
    } else if (registrasi.tahap == 1) {
      teksUtama = 'Lanjut ke Konfirmasi';
    } else {
      teksUtama = 'Kirim Pendaftaran';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          if (registrasi.tahap > 0) ...[
            OutlinedButton(
              onPressed: registrasi.sedangMengirim ? null : _kembali,

              style: OutlinedButton.styleFrom(
                foregroundColor: _warnaTeks,

                side: BorderSide(color: _emas, width: 1.2),

                minimumSize: const Size(48, 58),

                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),

              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 17),

                  SizedBox(width: 5),

                  Text(
                    'Kembali',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),
          ],

          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),

              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,

                  colors: registrasi.sedangMengirim
                      ? const [Color(0xFF69877A), Color(0xFF476659)]
                      : const [
                          Color(0xFF218C67),
                          Color(0xFF075C43),
                          Color(0xFF033B2B),
                        ],
                ),

                borderRadius: BorderRadius.circular(17),

                border: Border.all(color: _emas, width: 1.3),

                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),

                  BoxShadow(
                    color: _emas.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),

              child: FilledButton(
                onPressed: registrasi.sedangMengirim
                    ? null
                    : registrasi.tahap == 2
                    ? _kirimPendaftaran
                    : _lanjutTahap,

                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,

                  shadowColor: Colors.transparent,
                  elevation: 0,

                  minimumSize: const Size(0, 58),

                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 15,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),

                child: registrasi.sedangMengirim
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFFF2D88A),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Text(
                              teksUtama,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.15,
                              ),
                            ),
                          ),

                          const SizedBox(width: 6),

                          Icon(
                            registrasi.tahap == 2
                                ? Icons.send_rounded
                                : Icons.arrow_forward_rounded,
                            color: const Color(0xFFF2D88A),
                            size: 20,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _halamanBerhasil() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _warnaKartu,
            _darkMode ? const Color(0xFF153B2D) : const Color(0xFFFFF8E7),
            _darkMode ? const Color(0xFF0C241C) : const Color(0xFFE8F4EB),
          ],
        ),

        borderRadius: BorderRadius.circular(30),

        border: Border.all(color: _emas.withValues(alpha: 0.60), width: 1.5),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.20),
            blurRadius: 35,
            offset: const Offset(0, 16),
          ),

          BoxShadow(
            color: _emas.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.65, end: 1),

            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,

            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },

            child: Container(
              width: 132,
              height: 132,
              padding: const EdgeInsets.all(9),

              decoration: BoxDecoration(
                color: _darkMode ? const Color(0xFF203F32) : _hijauMuda,

                shape: BoxShape.circle,

                border: Border.all(color: _emas.withValues(alpha: 0.40)),

                boxShadow: [
                  BoxShadow(
                    color: _emas.withValues(alpha: 0.18),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),

              child: Container(
                padding: const EdgeInsets.all(5),

                decoration: const BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFF2C2),
                      Color(0xFFD4AF37),
                      Color(0xFFA77A15),
                      Color(0xFFF7D77B),
                    ],
                  ),
                ),

                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF26936E),
                        Color(0xFF064E3B),
                        Color(0xFF033B2B),
                      ],
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFFFFE7A0),
                    size: 54,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Registrasi Berhasil',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _warnaTeks,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pendaftaran pengelola berhasil dikirim. '
            'Silakan menuju halaman login.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _warnaTeksPendukung, height: 1.5),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _hijauUtama,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Ke Halaman Login'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final registrasi = context.watch<RegistrasiPengelolaProvider>();

    return Scaffold(
      backgroundColor: _warnaLatar,
      appBar: AppBar(
        backgroundColor: _hijauGelap,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'PandeglangTrip.',
          style: TextStyle(color: _emas, fontWeight: FontWeight.w800),
        ),
        leading: registrasi.tahap == 3
            ? null
            : IconButton(
                onPressed: registrasi.sedangMengirim ? null : _kembali,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        actions: [
          IconButton(
            tooltip: _darkMode ? 'Gunakan tema terang' : 'Gunakan tema gelap',
            onPressed: _gantiTema,
            icon: Icon(
              _darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: _emas,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: registrasi.tahap == 3
                  ? _halamanBerhasil()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF123C32), Color(0xFF176A51)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: _emas.withValues(alpha: 0.7),
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'REGISTRASI PENGELOLA',
                                style: TextStyle(
                                  color: _emas,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Bergabung sebagai pengelola',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Kelola destinasi wisata melalui '
                                'PandeglangTrip.',
                                style: TextStyle(
                                  color: Color(0xFFD9E8DE),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        _indikatorTahap(registrasi.tahap),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _darkMode
                                  ? const [
                                      Color(0xFF1C3B31),
                                      Color(0xFF102A23),
                                      Color(0xFF0C211B),
                                    ]
                                  : const [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFFFFEF9),
                                      Color(0xFFF4F8F3),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: _darkMode ? 0.45 : 0.35),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF064E3B)
                                    .withValues(alpha: _darkMode ? 0.30 : 0.16),
                                blurRadius: 35,
                                spreadRadius: 1,
                                offset: const Offset(0, 18),
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: _darkMode ? 0.30 : 0.06,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                              BoxShadow(
                                color: const Color(0xFFD4AF37)
                                    .withValues(alpha: 0.07),
                                blurRadius: 25,
                                offset: const Offset(0, -3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (registrasi.tahap == 0)
                                _tahapDataPribadi(registrasi),
                              if (registrasi.tahap == 1)
                                _tahapDokumen(registrasi),
                              if (registrasi.tahap == 2)
                                _tahapKonfirmasi(registrasi),
                              const SizedBox(height: 12),
                              _tombolNavigasi(registrasi),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
