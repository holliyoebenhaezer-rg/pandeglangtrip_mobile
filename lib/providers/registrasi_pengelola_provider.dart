import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class RegistrasiPengelolaProvider extends ChangeNotifier {
  // 0 = Data pribadi
  // 1 = Dokumen
  // 2 = Konfirmasi
  // 3 = Registrasi berhasil
  int _tahap = 0;

  bool _sedangMengirim = false;
  String? _pesanKesalahan;

  String _namaLengkap = '';
  String _email = '';
  String _password = '';
  String _konfirmasiPassword = '';
  String _noWhatsApp = '';
  String _kontakAlternatif = '';
  String _alamatDomisili = '';

  PlatformFile? _fotoProfil;
  PlatformFile? _fotoKtp;
  PlatformFile? _suratKewenangan;

  bool _persetujuan1 = false;
  bool _persetujuan2 = false;
  bool _persetujuan3 = false;

  // Data yang digunakan oleh halaman registrasi.
  int get tahap => _tahap;

  bool get sedangMengirim => _sedangMengirim;

  String? get pesanKesalahan => _pesanKesalahan;

  String get namaLengkap => _namaLengkap;

  String get email => _email;

  String get password => _password;

  String get konfirmasiPassword => _konfirmasiPassword;

  String get noWhatsApp => _noWhatsApp;

  String get kontakAlternatif => _kontakAlternatif;

  String get alamatDomisili => _alamatDomisili;

  PlatformFile? get fotoProfil => _fotoProfil;

  PlatformFile? get fotoKtp => _fotoKtp;

  PlatformFile? get suratKewenangan => _suratKewenangan;

  bool get persetujuan1 => _persetujuan1;

  bool get persetujuan2 => _persetujuan2;

  bool get persetujuan3 => _persetujuan3;

  bool get semuaPersetujuan => _persetujuan1 && _persetujuan2 && _persetujuan3;

  // Mengubah data pribadi.
  void ubahNamaLengkap(String nilai) {
    _namaLengkap = nilai;
    notifyListeners();
  }

  void ubahEmail(String nilai) {
    _email = nilai;
    notifyListeners();
  }

  void ubahPassword(String nilai) {
    _password = nilai;
    notifyListeners();
  }

  void ubahKonfirmasiPassword(String nilai) {
    _konfirmasiPassword = nilai;
    notifyListeners();
  }

  void ubahNoWhatsApp(String nilai) {
    _noWhatsApp = nilai;
    notifyListeners();
  }

  void ubahKontakAlternatif(String nilai) {
    _kontakAlternatif = nilai;
    notifyListeners();
  }

  void ubahAlamatDomisili(String nilai) {
    _alamatDomisili = nilai;
    notifyListeners();
  }

  // Mengubah berkas yang dipilih.
  void ubahFotoProfil(PlatformFile? file) {
    _fotoProfil = file;
    notifyListeners();
  }

  void ubahFotoKtp(PlatformFile? file) {
    _fotoKtp = file;
    notifyListeners();
  }

  void ubahSuratKewenangan(PlatformFile? file) {
    _suratKewenangan = file;
    notifyListeners();
  }

  // Mengubah persetujuan.
  void ubahPersetujuan1(bool nilai) {
    _persetujuan1 = nilai;
    notifyListeners();
  }

  void ubahPersetujuan2(bool nilai) {
    _persetujuan2 = nilai;
    notifyListeners();
  }

  void ubahPersetujuan3(bool nilai) {
    _persetujuan3 = nilai;
    notifyListeners();
  }

  // Pindah ke tahap berikutnya setelah halaman memvalidasi data.
  void lanjutTahap() {
    if (_sedangMengirim || _tahap >= 2) return;

    _tahap++;
    _pesanKesalahan = null;
    notifyListeners();
  }

  // Kembali ke tahap sebelumnya.
  void kembaliTahap() {
    if (_sedangMengirim || _tahap <= 0 || _tahap == 3) return;

    _tahap--;
    _pesanKesalahan = null;
    notifyListeners();
  }

  // Membuka tahap sebelumnya melalui tombol Ubah.
  void bukaTahapSebelumnya(int tujuan) {
    if (_sedangMengirim || _tahap == 3) return;

    if (tujuan < 0 || tujuan > 2 || tujuan >= _tahap) {
      return;
    }

    _tahap = tujuan;
    _pesanKesalahan = null;
    notifyListeners();
  }

  // Menandai bahwa pengiriman ke API sedang berlangsung.
  void mulaiMengirim() {
    if (_sedangMengirim) return;

    _sedangMengirim = true;
    _pesanKesalahan = null;
    notifyListeners();
  }

  // Dipanggil setelah API memberikan respons berhasil.
  void pengirimanBerhasil() {
    _sedangMengirim = false;
    _pesanKesalahan = null;
    _tahap = 3;

    _password = '';
    _konfirmasiPassword = '';

    notifyListeners();
  }

  // Menyimpan pesan apabila pengiriman gagal.
  void pengirimanGagal(String pesan) {
    _sedangMengirim = false;
    _pesanKesalahan = pesan;
    notifyListeners();
  }

  void hapusPesanKesalahan() {
    if (_pesanKesalahan == null) return;

    _pesanKesalahan = null;
    notifyListeners();
  }

  // Mengosongkan data registrasi.
  void resetRegistrasi() {
    _tahap = 0;
    _sedangMengirim = false;
    _pesanKesalahan = null;

    _namaLengkap = '';
    _email = '';
    _password = '';
    _konfirmasiPassword = '';
    _noWhatsApp = '';
    _kontakAlternatif = '';
    _alamatDomisili = '';

    _fotoProfil = null;
    _fotoKtp = null;
    _suratKewenangan = null;

    _persetujuan1 = false;
    _persetujuan2 = false;
    _persetujuan3 = false;

    notifyListeners();
  }
}
