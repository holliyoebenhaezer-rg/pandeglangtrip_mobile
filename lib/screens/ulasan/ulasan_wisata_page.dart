import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ulasan_wisata_model.dart';
import '../../providers/ulasan_wisata_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'ulasan_wisata_form_page.dart';
import 'ulasan_wisata_detail_page.dart';

class UlasanWisataPage extends StatelessWidget {
  final int idPemesanan;

  const UlasanWisataPage({super.key, required this.idPemesanan});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          UlasanWisataProvider(context.read<ApiService>())
            ..loadPengelolaan(idPemesanan),
      child: _UlasanWisataView(idPemesanan: idPemesanan),
    );
  }
}

class _UlasanWisataView extends StatefulWidget {
  final int idPemesanan;

  const _UlasanWisataView({required this.idPemesanan});

  @override
  State<_UlasanWisataView> createState() => _UlasanWisataViewState();
}

class _UlasanWisataViewState extends State<_UlasanWisataView> {
  bool _memproses = false;

  Future<void> _refresh() async {
    await context.read<UlasanWisataProvider>().loadPengelolaan(
      widget.idPemesanan,
    );
  }

  void _pesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _bukaDetail(int idUlasan, {bool histori = false}) async {
    final provider = context.read<UlasanWisataProvider>();

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UlasanWisataDetailPage(
          provider: provider,
          idUlasan: idUlasan,
          histori: histori,
        ),
      ),
    );

    if (mounted) await _refresh();
  }

  Future<void> _ubahUlasan(PengelolaanUlasanModel data) async {
    final provider = context.read<UlasanWisataProvider>();

    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UlasanWisataFormPage(
          provider: provider,
          pemesanan: data.pemesanan,
          ulasan: data.ulasanAktif!,
          media: data.media,
        ),
      ),
    );

    if (berhasil == true && mounted) {
      await _refresh();
    }
  }

  Future<void> _hapusUlasan(int idUlasan) async {
    final provider = context.read<UlasanWisataProvider>();

    setState(() => _memproses = true);

    try {
      final disetujui = await tampilkanKonfirmasiHapusUlasan(
        context: context,
        provider: provider,
        jenis: 'ulasan',
        id: idUlasan,
      );

      if (!disetujui || !mounted) return;

      final pesan = await provider.hapusUlasan(idUlasan);

      if (!mounted) return;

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UlasanWisataProvider>();
    final data = provider.pengelolaan;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Ulasan Wisata')),
      body: provider.loading && data == null
          ? const Center(child: CircularProgressIndicator())
          : data == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.error ?? 'Data tidak tersedia.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _refresh,
                      child: const Text('Coba kembali'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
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
                          _judul(),

                          const SizedBox(height: 16),

                          _informasiPemesanan(data.pemesanan),

                          const SizedBox(height: 16),

                          if (provider.error != null) ...[
                            _informasi(
                              provider.error!,
                              Icons.error_outline,
                              Colors.red.shade50,
                            ),
                            const SizedBox(height: 16),
                          ],

                          if (data.ulasanAktif != null)
                            _ulasanAktif(data, provider)
                          else if (data.kelayakan.layak) ...[
                            _informasi(
                              data.kelayakan.alasan,
                              Icons.check_circle_outline,
                              AppColors.mintSoft,
                            ),

                            const SizedBox(height: 16),

                            UlasanWisataForm(
                              key: ValueKey(data.pemesanan.id),
                              provider: provider,
                              pemesanan: data.pemesanan,
                              onSaved: () async {
                                await _refresh();
                              },
                            ),
                          ] else
                            _belumLayak(data.kelayakan.alasan),

                          const SizedBox(height: 16),

                          _histori(data.historiUlasan),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _judul() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.heroOverlay, AppColors.accent],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.rate_review_outlined, size: 30, color: AppColors.gold),
          SizedBox(height: 16),
          Text(
            'Ulasan Wisata',
            style: TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bagikan pengalaman perjalanan Anda dan bantu '
            'wisatawan lainnya mengenal destinasi Pandeglang.',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _informasiPemesanan(PemesananUlasanModel data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Pemesanan',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.accent,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.namaDestinasi,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.bookingCode,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kunjungan: ${AppFormatters.formatDate(data.tanggalKunjungan?.toIso8601String())}',
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(
                          data.status == 'PAID' ? 'Dibayar' : data.status,
                        ),
                        backgroundColor: AppColors.mintSoft,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _ulasanAktif(
    PengelolaanUlasanModel data,
    UlasanWisataProvider provider,
  ) {
    final ulasan = data.ulasanAktif!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Ulasan Anda',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text('Aktif'),
                  backgroundColor: AppColors.mintSoft,
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 10),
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
            const SizedBox(height: 14),
            Text(ulasan.teksUlasan, style: const TextStyle(height: 1.6)),
            if (data.media.isNotEmpty) ...[
              const SizedBox(height: 16),
              MediaUlasanView(provider: provider, media: data.media),
            ],
            if (data.adaTanggapanPengelola) ...[
              const SizedBox(height: 16),
              _informasi(
                'Pengelola telah memberikan tanggapan '
                'terhadap ulasan Anda.',
                Icons.chat_outlined,
                AppColors.mintSoft,
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _memproses
                      ? null
                      : () => _bukaDetail(ulasan.idUlasan),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Lihat Detail'),
                ),
                OutlinedButton.icon(
                  onPressed: _memproses ? null : () => _ubahUlasan(data),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Ubah'),
                ),
                OutlinedButton.icon(
                  onPressed: _memproses
                      ? null
                      : () => _hapusUlasan(ulasan.idUlasan),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _belumLayak(String alasan) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              color: AppColors.accent,
              size: 42,
            ),
            const SizedBox(height: 12),
            const Text(
              'Ulasan belum tersedia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              alasan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _informasi(String pesan, IconData icon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(width: 12),
          Expanded(child: Text(pesan)),
        ],
      ),
    );
  }

  Widget _histori(List<UlasanWisataModel> histori) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.history, color: AppColors.accent),
                SizedBox(width: 10),
                Text(
                  'Histori Ulasan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Riwayat ulasan yang telah diarsipkan.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            if (histori.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 36,
                        color: AppColors.muted,
                      ),
                      SizedBox(height: 10),
                      Text('Belum ada histori ulasan.'),
                    ],
                  ),
                ),
              )
            else
              ...histori.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RatingUlasan(rating: item.rating),
                      const SizedBox(height: 8),
                      Text(
                        'Diarsipkan: ${AppFormatters.formatDateTime(item.deletedAt?.toIso8601String())}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _bukaDetail(item.idUlasan, histori: true),
                        icon: const Icon(Icons.history),
                        label: const Text('Lihat Histori'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
