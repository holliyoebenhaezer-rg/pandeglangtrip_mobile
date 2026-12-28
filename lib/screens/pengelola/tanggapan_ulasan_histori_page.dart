import 'package:flutter/material.dart';

import '../../models/tanggapan_ulasan_model.dart';
import '../../providers/tanggapan_ulasan_provider.dart';
import '../../services/api_service.dart';

import 'tanggapan_ulasan_detail_page.dart';

class TanggapanUlasanHistoriPage extends StatefulWidget {
  final TanggapanUlasanProvider provider;

  const TanggapanUlasanHistoriPage({super.key, required this.provider});

  @override
  State<TanggapanUlasanHistoriPage> createState() =>
      _TanggapanUlasanHistoriPageState();
}

class _TanggapanUlasanHistoriPageState
    extends State<TanggapanUlasanHistoriPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const muted = Color(0xFF718078);

  late Future<HistoriTanggapanModel> _future;

  @override
  void initState() {
    super.initState();

    _future = widget.provider.ambilHistori();
  }

  void _muatUlang({int page = 1}) {
    setState(() {
      _future = widget.provider.ambilHistori(page: page);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: const Text(
          'Histori Ulasan',

          style: TextStyle(color: gold, fontWeight: FontWeight.bold),
        ),
      ),

      body: FutureBuilder<HistoriTanggapanModel>(
        future: _future,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          if (snapshot.hasError) {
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
                          : 'Histori ulasan gagal dimuat.',

                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 14),

                    FilledButton(
                      onPressed: () => _muatUlang(),

                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final hasil = snapshot.data;

          if (hasil == null) {
            return const SizedBox.shrink();
          }

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _header(hasil.pagination.total),

                      const SizedBox(height: 18),

                      if (hasil.data.isEmpty)
                        _kosong()
                      else
                        ...hasil.data.map(_kartuHistori),

                      if (hasil.pagination.lastPage > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            IconButton(
                              tooltip: 'Halaman sebelumnya',

                              onPressed: hasil.pagination.currentPage > 1
                                  ? () => _muatUlang(
                                      page: hasil.pagination.currentPage - 1,
                                    )
                                  : null,

                              icon: const Icon(Icons.chevron_left),
                            ),

                            Text(
                              '${hasil.pagination.currentPage}'
                              ' / ${hasil.pagination.lastPage}',
                            ),

                            IconButton(
                              tooltip: 'Halaman berikutnya',

                              onPressed: hasil.pagination.hasMorePages
                                  ? () => _muatUlang(
                                      page: hasil.pagination.currentPage + 1,
                                    )
                                  : null,

                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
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

  Widget _header(int total) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [forest, emerald]),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.history_rounded, color: gold, size: 30),

          const SizedBox(height: 12),

          const Text(
            'Histori Ulasan Wisatawan',

            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Riwayat ulasan yang dihapus dan disimpan '
            'sebagai histori.',
            style: TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 15),

          Text(
            '$total ulasan dalam histori',

            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kosong() {
    return Container(
      padding: const EdgeInsets.all(32),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: const Column(
        children: [
          Icon(Icons.history_rounded, color: muted, size: 48),

          SizedBox(height: 12),

          Text(
            'Belum Ada Histori',

            style: TextStyle(
              color: forest,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Ulasan yang tersimpan dalam histori '
            'akan muncul di halaman ini.',

            textAlign: TextAlign.center,

            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget _kartuHistori(TanggapanUlasanModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: const Color(0xFFE2E7E1)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE5EFE8),
                foregroundColor: forest,
                child: Icon(Icons.person_outline),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  item.namaWisatawan,

                  style: const TextStyle(
                    color: forest,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Chip(label: Text('Histori')),
            ],
          ),

          const Divider(height: 25),

          Text(
            item.namaDestinasi,

            style: const TextStyle(color: forest, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              for (int i = 1; i <= 5; i++)
                Icon(
                  i <= item.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,

                  color: darkGold,
                  size: 19,
                ),

              const SizedBox(width: 7),

              Text('${item.rating}/5'),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            item.teksUlasan ?? '-',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(color: forest, height: 1.5),
          ),

          const SizedBox(height: 12),

          Text(
            item.deletedAt == null
                ? 'Status: Histori'
                : 'Dihapus: '
                      '${MaterialLocalizations.of(context).formatMediumDate(item.deletedAt!.toLocal())}',

            style: const TextStyle(color: muted, fontSize: 12),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: forest),

              onPressed: () {
                Navigator.push<void>(
                  context,

                  MaterialPageRoute(
                    builder: (_) => TanggapanUlasanDetailPage(
                      provider: widget.provider,
                      idUlasan: item.idUlasan,
                      histori: true,
                    ),
                  ),
                );
              },

              icon: const Icon(Icons.visibility_outlined),

              label: const Text('Lihat Histori'),
            ),
          ),
        ],
      ),
    );
  }
}
