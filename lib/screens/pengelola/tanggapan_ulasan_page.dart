import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/tanggapan_ulasan_model.dart';
import '../../providers/tanggapan_ulasan_provider.dart';
import '../../services/api_service.dart';

import 'tanggapan_ulasan_detail_page.dart';
import 'tanggapan_ulasan_histori_page.dart';

class TanggapanUlasanPage extends StatefulWidget {
  const TanggapanUlasanPage({super.key});

  @override
  State<TanggapanUlasanPage> createState() => _TanggapanUlasanPageState();
}

class _TanggapanUlasanPageState extends State<TanggapanUlasanPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  final _pencarian = TextEditingController();

  late final TanggapanUlasanProvider _provider;
  late Future<DaftarTanggapanModel> _future;

  int _destinasi = 0;
  int _rating = 0;
  int _page = 1;

  String _sentimen = '';
  String _status = '';

  @override
  void initState() {
    super.initState();

    _provider = TanggapanUlasanProvider(context.read<ApiService>());

    _future = _ambilData();
  }

  Future<DaftarTanggapanModel> _ambilData() {
    return _provider.ambilDaftar(
      kataKunci: _pencarian.text,
      idDestinasi: _destinasi == 0 ? null : _destinasi,
      rating: _rating == 0 ? null : _rating,
      sentimen: _sentimen,
      statusTanggapan: _status,
      page: _page,
    );
  }

  void _muatUlang({int page = 1}) {
    setState(() {
      _page = page;
      _future = _ambilData();
    });
  }

  Future<void> _refresh() async {
    _muatUlang(page: _page);

    try {
      await _future;
    } catch (_) {
      // Kesalahan ditampilkan oleh FutureBuilder.
    }
  }

  void _resetFilter() {
    setState(() {
      _pencarian.clear();
      _destinasi = 0;
      _rating = 0;
      _sentimen = '';
      _status = '';
      _page = 1;
      _future = _ambilData();
    });
  }

  @override
  void dispose() {
    _pencarian.dispose();
    super.dispose();
  }

  BoxDecoration _dekorasi() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE5E8E3)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: const Text(
          'Tanggapan Ulasan',
          style: TextStyle(color: gold, fontWeight: FontWeight.w700),
        ),

        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => _muatUlang(page: _page),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: FutureBuilder<DaftarTanggapanModel>(
        future: _future,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          if (snapshot.hasError &&
              snapshot.connectionState != ConnectionState.waiting) {
            final error = snapshot.error;

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(Icons.error_outline, size: 42, color: muted),

                    const SizedBox(height: 12),

                    Text(
                      error is ApiException
                          ? error.message
                          : 'Daftar ulasan gagal dimuat.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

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

          return RefreshIndicator(
            color: emerald,
            onRefresh: _refresh,

            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(16),

              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        _header(hasil),

                        const SizedBox(height: 18),

                        _statistik(hasil.statistik),

                        const SizedBox(height: 18),

                        _filter(hasil),

                        if (snapshot.connectionState == ConnectionState.waiting)
                          const LinearProgressIndicator(color: emerald),

                        const SizedBox(height: 22),

                        Text(
                          'Daftar Ulasan (${hasil.pagination.total})',
                          style: const TextStyle(
                            color: forest,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (hasil.data.isEmpty)
                          _kosong()
                        else
                          ...hasil.data.map(_kartuUlasan),

                        if (hasil.pagination.lastPage > 1)
                          _pagination(hasil.pagination),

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

  Widget _header(DaftarTanggapanModel hasil) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        gradient: const LinearGradient(colors: [forest, emerald]),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.forum_outlined, color: gold, size: 30),

          const SizedBox(height: 14),

          const Text(
            'Ulasan Wisatawan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Kelola tanggapan dan percakapan dengan wisatawan.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),

          const SizedBox(height: 15),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: gold,
              side: const BorderSide(color: gold),
            ),

            onPressed: () async {
              await Navigator.push<void>(
                context,

                MaterialPageRoute(
                  builder: (_) =>
                      TanggapanUlasanHistoriPage(provider: _provider),
                ),
              );

              if (mounted) {
                _muatUlang(page: _page);
              }
            },

            icon: const Icon(Icons.history),

            label: Text('Histori Ulasan (${hasil.jumlahHistori})'),
          ),
        ],
      ),
    );
  }

  Widget _statistik(StatistikTanggapanModel data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final kolom = constraints.maxWidth >= 650 ? 4 : 2;

            final lebar = (constraints.maxWidth - ((kolom - 1) * 10)) / kolom;

            return Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                _statCard(
                  'Total Ulasan',
                  '${data.totalUlasan}',
                  Icons.reviews_outlined,
                  emerald,
                  lebar,
                ),

                _statCard(
                  'Rata-rata Rating',
                  data.totalUlasan == 0
                      ? '\u2014'
                      : '${data.rataRataRating.toStringAsFixed(1)}/5',
                  Icons.star_outline,
                  darkGold,
                  lebar,
                ),

                _statCard(
                  'Sudah Ditanggapi',
                  '${data.sudahDitanggapi}',
                  Icons.check_circle_outline,
                  emerald,
                  lebar,
                ),

                _statCard(
                  'Belum Ditanggapi',
                  '${data.belumDitanggapi}',
                  Icons.pending_outlined,
                  darkGold,
                  lebar,
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(17),
          decoration: _dekorasi(),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Distribusi Rating',
                style: TextStyle(
                  color: forest,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 14),

              for (final item in [
                (5, data.rating5),
                (4, data.rating4),
                (3, data.rating3),
                (2, data.rating2),
                (1, data.rating1),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),

                  child: Row(
                    children: [
                      Text('${item.$1}'),

                      const SizedBox(width: 5),

                      const Icon(Icons.star_rounded, color: darkGold, size: 16),

                      const SizedBox(width: 12),

                      Expanded(
                        child: LinearProgressIndicator(
                          minHeight: 7,

                          borderRadius: BorderRadius.circular(8),

                          value: data.totalUlasan == 0
                              ? 0
                              : (item.$2 / data.totalUlasan)
                                    .clamp(0.0, 1.0)
                                    .toDouble(),

                          color: gold,

                          backgroundColor: sage,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Text('${item.$2}'),
                    ],
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        const Text(
          'Analisis Sentimen',
          style: TextStyle(
            color: forest,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 10),

        LayoutBuilder(
          builder: (context, constraints) {
            final kolom = constraints.maxWidth >= 650 ? 4 : 2;

            final lebar = (constraints.maxWidth - ((kolom - 1) * 10)) / kolom;

            return Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                _statCard(
                  'Positif',
                  '${data.positif}',
                  Icons.sentiment_satisfied_alt,
                  emerald,
                  lebar,
                ),

                _statCard(
                  'Netral',
                  '${data.netral}',
                  Icons.sentiment_neutral,
                  darkGold,
                  lebar,
                ),

                _statCard(
                  'Negatif',
                  '${data.negatif}',
                  Icons.sentiment_dissatisfied,
                  Colors.red.shade700,
                  lebar,
                ),

                _statCard(
                  'Belum Dianalisis',
                  '${data.belumDianalisis}',
                  Icons.analytics_outlined,
                  muted,
                  lebar,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _statCard(
    String label,
    String nilai,
    IconData icon,
    Color warna,
    double lebar,
  ) {
    return Container(
      width: lebar,
      padding: const EdgeInsets.all(15),
      decoration: _dekorasi(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            padding: const EdgeInsets.all(8),

            decoration: BoxDecoration(
              color: warna.withAlpha(24),
              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(icon, color: warna, size: 20),
          ),

          const SizedBox(height: 10),

          Text(label, style: const TextStyle(color: muted, fontSize: 12)),

          const SizedBox(height: 5),

          Text(
            nilai,
            style: const TextStyle(
              color: forest,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T value,
    List<DropdownMenuItem<T>> items,
    ValueChanged<T?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,
          style: const TextStyle(
            color: forest,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),

          decoration: BoxDecoration(
            color: ivory,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0E6E0)),
          ),

          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,

              style: const TextStyle(color: forest, fontSize: 13),

              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _filter(DaftarTanggapanModel hasil) {
    final daftarId = hasil.daftarDestinasi.map((item) => item.id).toSet();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _dekorasi(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Pencarian dan Filter',
            style: TextStyle(
              color: forest,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _pencarian,
            maxLength: 150,

            textInputAction: TextInputAction.search,

            onSubmitted: (_) => _muatUlang(),

            decoration: InputDecoration(
              hintText: 'Cari ulasan wisatawan...',
              counterText: '',
              prefixIcon: const Icon(Icons.search),

              suffixIcon: IconButton(
                onPressed: () => _muatUlang(),

                icon: const Icon(Icons.arrow_forward),
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 14),

          _dropdown<int>(
            'Destinasi Wisata',
            daftarId.contains(_destinasi) ? _destinasi : 0,

            [
              const DropdownMenuItem(value: 0, child: Text('Semua Destinasi')),

              ...hasil.daftarDestinasi.map(
                (item) => DropdownMenuItem(
                  value: item.id,
                  child: Text(
                    item.isDeleted ? '${item.name} (Dihapus)' : item.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],

            (value) {
              _destinasi = value ?? 0;
              _muatUlang();
            },
          ),

          const SizedBox(height: 12),

          _dropdown<int>(
            'Rating',
            _rating,

            [
              const DropdownMenuItem(value: 0, child: Text('Semua Rating')),

              for (int i = 5; i >= 1; i--)
                DropdownMenuItem(value: i, child: Text('$i Bintang')),
            ],

            (value) {
              _rating = value ?? 0;
              _muatUlang();
            },
          ),

          const SizedBox(height: 12),

          _dropdown<String>(
            'Sentimen',
            _sentimen,

            const [
              DropdownMenuItem(value: '', child: Text('Semua Sentimen')),

              DropdownMenuItem(value: 'positif', child: Text('Positif')),

              DropdownMenuItem(value: 'netral', child: Text('Netral')),

              DropdownMenuItem(value: 'negatif', child: Text('Negatif')),

              DropdownMenuItem(
                value: 'belum_dianalisis',
                child: Text('Belum Dianalisis'),
              ),
            ],

            (value) {
              _sentimen = value ?? '';
              _muatUlang();
            },
          ),

          const SizedBox(height: 12),

          _dropdown<String>(
            'Status Tanggapan',
            _status,

            const [
              DropdownMenuItem(value: '', child: Text('Semua Status')),

              DropdownMenuItem(
                value: 'sudah_ditanggapi',
                child: Text('Sudah Ditanggapi'),
              ),

              DropdownMenuItem(
                value: 'belum_ditanggapi',
                child: Text('Belum Ditanggapi'),
              ),
            ],

            (value) {
              _status = value ?? '';
              _muatUlang();
            },
          ),

          const SizedBox(height: 14),

          Align(
            alignment: Alignment.centerRight,

            child: OutlinedButton.icon(
              onPressed: _resetFilter,

              icon: const Icon(Icons.restart_alt),

              label: const Text('Reset Filter'),
            ),
          ),
        ],
      ),
    );
  }

  Color _warnaSentimen(TanggapanUlasanModel item) {
    switch (item.sentimen?.toLowerCase()) {
      case 'positif':
        return emerald;
      case 'negatif':
        return Colors.red.shade700;
      case 'netral':
        return darkGold;
      default:
        return muted;
    }
  }

  Widget _badge(String label, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: warna.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: warna,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _kartuUlasan(TanggapanUlasanModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: _dekorasi(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: sage,
                foregroundColor: emerald,
                child: Icon(Icons.person_outline),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      item.namaWisatawan,
                      style: const TextStyle(
                        color: forest,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    Text(
                      item.createdAt == null
                          ? '-'
                          : MaterialLocalizations.of(context)
                                .formatMediumDate(item.createdAt!.toLocal()),

                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),

              if (item.telahDiedit) _badge('Telah Diedit', muted),
            ],
          ),

          const Divider(height: 26),

          Text(
            item.namaDestinasi,

            style: const TextStyle(
              color: forest,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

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

              const SizedBox(width: 8),

              Text('${item.rating}/5'),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            item.teksUlasan ?? 'Tidak ada teks ulasan.',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(color: forest, height: 1.6),
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 7,
            runSpacing: 7,

            children: [
              _badge(item.labelSentimen, _warnaSentimen(item)),

              _badge(
                item.labelStatusTanggapan,
                item.sudahDitanggapi ? emerald : darkGold,
              ),
            ],
          ),

          const SizedBox(height: 13),

          Wrap(
            spacing: 15,
            runSpacing: 6,

            children: [
              Text(
                '${item.jumlahFoto} foto',
                style: const TextStyle(color: muted),
              ),

              Text(
                '${item.jumlahVideo} video',
                style: const TextStyle(color: muted),
              ),

              Text(
                '${item.jumlahTanggapan ?? 0} tanggapan',
                style: const TextStyle(color: muted),
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,

            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: gold,
              ),

              onPressed: () async {
                await Navigator.push<void>(
                  context,

                  MaterialPageRoute(
                    builder: (_) => TanggapanUlasanDetailPage(
                      provider: _provider,
                      idUlasan: item.idUlasan,
                    ),
                  ),
                );

                if (mounted) {
                  _muatUlang(page: _page);
                }
              },

              icon: const Icon(Icons.visibility_outlined),

              label: const Text('Lihat Detail Ulasan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kosong() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: _dekorasi(),

      child: const Column(
        children: [
          Icon(Icons.reviews_outlined, color: muted, size: 48),

          SizedBox(height: 12),

          Text(
            'Tidak ada ulasan',
            style: TextStyle(
              color: forest,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Belum ada ulasan yang sesuai dengan filter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget _pagination(PaginationTanggapanModel data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        IconButton(
          tooltip: 'Halaman sebelumnya',

          onPressed: data.currentPage > 1
              ? () => _muatUlang(page: data.currentPage - 1)
              : null,

          icon: const Icon(Icons.chevron_left),
        ),

        Text(
          '${data.currentPage} / ${data.lastPage}',
          style: const TextStyle(color: forest, fontWeight: FontWeight.bold),
        ),

        IconButton(
          tooltip: 'Halaman berikutnya',

          onPressed: data.hasMorePages
              ? () => _muatUlang(page: data.currentPage + 1)
              : null,

          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
