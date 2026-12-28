import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ulasan_wisata_model.dart';
import '../../providers/ulasan_wisata_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'ulasan_wisata_detail_page.dart';

class UlasanPublikPage extends StatefulWidget {
  final int idDestinasi;

  const UlasanPublikPage({super.key, required this.idDestinasi});

  @override
  State<UlasanPublikPage> createState() => _UlasanPublikPageState();
}

class _UlasanPublikPageState extends State<UlasanPublikPage> {
  late final UlasanWisataProvider _provider;
  late Future<UlasanPublikModel> _future;

  int _halaman = 1;

  static const warnaBintang = Color(0xFFD4A437);

  @override
  void initState() {
    super.initState();

    _provider = UlasanWisataProvider(context.read<ApiService>());

    _future = _provider.ambilUlasanPublik(widget.idDestinasi);
  }

  @override
  void dispose() {
    _provider.dispose();

    super.dispose();
  }

  Future<void> _muatHalaman(int halaman) async {
    if (halaman < 1) return;

    final future = _provider.ambilUlasanPublik(
      widget.idDestinasi,
      page: halaman,
    );

    setState(() {
      _halaman = halaman;
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Kesalahan ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan Destinasi')),
      body: FutureBuilder<UlasanPublikModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 42,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      snapshot.error?.toString() ??
                          'Ulasan destinasi tidak tersedia.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _muatHalaman(_halaman),
                      child: const Text('Coba kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () => _muatHalaman(_halaman),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),

                        const SizedBox(height: 16),

                        _informasiDestinasi(data),

                        const SizedBox(height: 16),

                        _statistikRating(data.statistik),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Semua Ulasan',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Text(
                              '${data.total} ulasan · Terbaru',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        if (data.daftar.isEmpty)
                          _ulasanKosong()
                        else
                          ...data.daftar.map(
                            (ulasan) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _kartuUlasan(ulasan),
                            ),
                          ),

                        if (data.lastPage > 1) ...[
                          const SizedBox(height: 16),
                          _pagination(data),
                        ],

                        const SizedBox(height: 24),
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

  // ==================================================
  // HEADER
  // ==================================================

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.heroOverlay, AppColors.accent],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.reviews_outlined, size: 30, color: AppColors.gold),
          SizedBox(height: 16),
          Text(
            'Ulasan Wisatawan',
            style: TextStyle(
              fontSize: 25,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Kenali destinasi melalui pengalaman '
            'wisatawan yang telah berkunjung.',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // INFORMASI DESTINASI
  // ==================================================

  Widget _informasiDestinasi(UlasanPublikModel data) {
    final rating = data.statistik.rataRataRating
        .toStringAsFixed(1)
        .replaceAll('.', ',');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.location_on_outlined,
                size: 32,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Destinasi Wisata',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.namaDestinasi,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  if (data.lokasi != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      data.lokasi!,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: warnaBintang,
                        size: 21,
                      ),
                      Text('$rating / 5'),
                      Text('· ${data.statistik.totalUlasan} ulasan'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // STATISTIK RATING
  // ==================================================

  Widget _statistikRating(StatistikRatingModel data) {
    final rataRata = data.rataRataRating;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Penilaian Wisatawan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: rataRata
                              .toStringAsFixed(1)
                              .replaceAll('.', ','),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                        const TextSpan(
                          text: ' / 5',
                          style: TextStyle(
                            fontSize: 19,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 3,
                    children: List.generate(5, (index) {
                      final nilai = index + 1;

                      final icon = rataRata >= nilai
                          ? Icons.star_rounded
                          : rataRata >= nilai - 0.5
                          ? Icons.star_half_rounded
                          : Icons.star_border_rounded;

                      return Icon(icon, color: warnaBintang, size: 28);
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Berdasarkan ${data.totalUlasan} ulasan wisatawan',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            for (int rating = 5; rating >= 1; rating--)
              _distribusiRating(
                rating: rating,
                jumlah: data.distribusiRating[rating] ?? 0,
                progress: data.persentaseRating(rating),
              ),
          ],
        ),
      ),
    );
  }

  Widget _distribusiRating({
    required int rating,
    required int jumlah,
    required double progress,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Row(
              children: [
                Text('$rating'),
                const SizedBox(width: 4),
                const Icon(Icons.star_rounded, color: warnaBintang, size: 18),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 9,
                value: progress.clamp(0.0, 1.0).toDouble(),
                color: warnaBintang,
                backgroundColor: AppColors.mintSoft,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 32,
            child: Text('$jumlah', textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // KARTU ULASAN PUBLIK
  // ==================================================

  Widget _kartuUlasan(UlasanWisataModel ulasan) {
    final percakapanAktif = ulasan.percakapan
        .where((pesan) => !pesan.isDeleted)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.mintSoft,
                  child: Icon(Icons.person_outline, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ulasan.namaWisatawan ?? 'Wisatawan',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        AppFormatters.formatDateTime(
                          ulasan.createdAt?.toIso8601String(),
                        ),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      if (ulasan.isEdited)
                        const Text(
                          'Telah diedit',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            RatingUlasan(rating: ulasan.rating),
            const SizedBox(height: 14),
            Text(
              ulasan.teksUlasan,
              style: const TextStyle(height: 1.6, fontSize: 14),
            ),
            if (ulasan.media.isNotEmpty) ...[
              const SizedBox(height: 18),
              MediaUlasanView(
                provider: _provider,
                media: ulasan.media,
                publik: true,
              ),
            ],
            if (percakapanAktif.isNotEmpty) ...[
              const SizedBox(height: 16),
              ExpansionTile(
                key: ValueKey('percakapan_${ulasan.idUlasan}'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.accent,
                ),
                title: Text(
                  'Lihat Percakapan (${percakapanAktif.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
                children: percakapanAktif.map(_pesanPublik).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==================================================
  // PERCAKAPAN PUBLIK
  // ==================================================

  Widget _pesanPublik(PercakapanUlasanModel pesan) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pesan.isPengelola ? AppColors.mintSoft : AppColors.pageBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                pesan.isPengelola ? Icons.store_outlined : Icons.person_outline,
                size: 19,
                color: AppColors.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pesan.isPengelola
                      ? 'Pengelola Destinasi'
                      : pesan.namaPengirim,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppFormatters.formatDateTime(pesan.createdAt?.toIso8601String()),
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          if (pesan.isEdited)
            const Text(
              'Telah diedit',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          const SizedBox(height: 10),
          Text(pesan.teksPesan ?? '', style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }

  // ==================================================
  // KONDISI ULASAN KOSONG
  // ==================================================

  Widget _ulasanKosong() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(Icons.rate_review_outlined, color: AppColors.accent, size: 48),
            SizedBox(height: 16),
            Text(
              'Belum ada ulasan wisatawan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Ulasan dari wisatawan yang telah berhasil '
              'melakukan pembayaran tiket destinasi '
              'akan ditampilkan di halaman ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // PAGINATION
  // ==================================================

  Widget _pagination(UlasanPublikModel data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Halaman sebelumnya',
          onPressed: data.currentPage > 1
              ? () => _muatHalaman(data.currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        const SizedBox(width: 8),
        Text(
          '${data.currentPage} / ${data.lastPage}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Halaman berikutnya',
          onPressed: data.hasMorePages
              ? () => _muatHalaman(data.currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
