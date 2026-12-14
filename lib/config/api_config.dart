class ApiConfig {
  /// Default Base URL untuk koneksi iPhone fisik -> Windows Laravel via Ngrok (Opsi A).
  /// Jalankan: `php artisan serve --port=8000` dan `ngrok http 8000`,
  /// lalu ubah URL ini atau perbarui langsung di tombol Pengaturan Server di dalam aplikasi.
  static const String defaultBaseUrl =
      'https://luminous-detector-concur.ngrok-free.dev/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);

  /// 9 chip filter minat wajib pada Modul 2 (Content-Based Filtering / FK-02).
  static const List<String> cbfInterests = [
    'Pantai',
    'Alam',
    'Petualangan',
    'Budaya',
    'Sejarah',
    'Snorkeling',
    'Keluarga',
    'Trekking',
    'Kuliner',
  ];

  /// 5 kanal simulasi pembayaran digital internal pada Modul 5 (FK-04).
  static const List<String> paymentMethods = [
    'QRIS',
    'DANA',
    'OVO',
    'GOPAY',
    'TRANSFER_BANK',
  ];
}
