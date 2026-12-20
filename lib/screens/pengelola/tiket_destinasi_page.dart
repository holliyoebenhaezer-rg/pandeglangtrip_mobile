import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/tiket_destinasi_model.dart';
import 'package:pandeglangtrip_mobile/providers/tiket_destinasi_provider.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/tiket_destinasi_tambah_page.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/tiket_destinasi_detail_page.dart';

class TiketDestinasiPage extends StatelessWidget {
  const TiketDestinasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          TiketDestinasiProvider(context.read<ApiService>())..loadDestinasi(),

      child: const _TiketDestinasiView(),
    );
  }
}

class _TiketDestinasiView extends StatefulWidget {
  const _TiketDestinasiView();

  @override
  State<_TiketDestinasiView> createState() => _TiketDestinasiViewState();
}

class _TiketDestinasiViewState extends State<_TiketDestinasiView> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(22),

      border: Border.all(color: const Color(0xFFE0E8E1)),

      boxShadow: const [
        BoxShadow(
          color: Color(0x14103C32),
          blurRadius: 22,
          offset: Offset(0, 8),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TiketDestinasiProvider>();

    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,
        elevation: 0,

        title: const Text(
          'Kelola Tiket Destinasi',
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: emerald,
          onRefresh: provider.refreshDestinasi,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.all(18),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    _buildHero(),

                    const SizedBox(height: 16),

                    FilledButton.icon(
                      onPressed: provider.loading
                          ? null
                          : () => _bukaTambah(provider),

                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: forest,

                        padding: const EdgeInsets.symmetric(vertical: 16),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),

                      icon: const Icon(Icons.add_rounded, size: 23),

                      label: const Text(
                        'Tambah Destinasi',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    if (provider.statistik != null)
                      _buildStatistik(provider.statistik!),

                    const SizedBox(height: 22),

                    _buildSearch(provider),

                    const SizedBox(height: 12),

                    _buildFilter(provider),

                    const SizedBox(height: 24),

                    _sectionTitle('Daftar Destinasi'),

                    const SizedBox(height: 15),

                    if (provider.loading)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(color: emerald),
                        ),
                      )
                    else if (provider.error != null)
                      _buildError(provider)
                    else if (provider.daftar.isEmpty)
                      _buildEmpty()
                    else
                      _buildDaftar(provider),

                    const SizedBox(height: 20),

                    _buildPagination(provider),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _bukaTambah(TiketDestinasiProvider provider) async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TiketDestinasiTambahPage(provider: provider),
      ),
    );

    if (!mounted || berhasil != true) return;

    _searchController.clear();

    await provider.loadDestinasi(kataKunci: '', status: '', page: 1);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Destinasi berhasil disimpan sebagai Draft.'),
        backgroundColor: forest,
      ),
    );
  }

  // ==================================================
  // HEADER UTAMA
  // ==================================================

  Widget _buildHero() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF09382B), Color(0xFF126247), Color(0xFF21856A)],

          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(26),

        border: Border.all(color: gold, width: 0.8),

        boxShadow: const [
          BoxShadow(
            color: Color(0x40103C32),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),

        child: Stack(
          children: [
            Positioned(
              right: -65,
              top: -80,

              child: Container(
                width: 230,
                height: 230,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  border: Border.all(color: const Color(0x35DCC078), width: 23),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Container(
                    width: 52,
                    height: 52,

                    decoration: BoxDecoration(
                      color: const Color(0x25FFFFFF),
                      borderRadius: BorderRadius.circular(15),

                      border: Border.all(color: const Color(0x80DCC078)),
                    ),

                    child: const Icon(
                      Icons.confirmation_number_outlined,
                      color: gold,
                      size: 29,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Destinasi Anda',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Kelola informasi, tiket, dan '
                    'publikasi destinasi wisata.',
                    style: TextStyle(
                      color: Color(0xFFD4E6DC),
                      fontSize: 13,
                      height: 1.7,
                    ),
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
  // STATISTIK DESTINASI
  // ==================================================

  Widget _buildStatistik(StatistikTiketDestinasi statistik) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760
            ? 4
            : constraints.maxWidth >= 290
            ? 2
            : 1;

        final width = (constraints.maxWidth - ((columns - 1) * 12)) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,

          children: [
            SizedBox(
              width: width,
              child: _statCard(
                'Total Destinasi',
                statistik.total,
                Icons.location_on_outlined,
                emerald,
              ),
            ),

            SizedBox(
              width: width,
              child: _statCard(
                'Draft',
                statistik.draft,
                Icons.edit_note_rounded,
                darkGold,
              ),
            ),

            SizedBox(
              width: width,
              child: _statCard(
                'Dipublikasikan',
                statistik.dipublikasikan,
                Icons.check_circle_outline,
                emerald,
              ),
            ),

            SizedBox(
              width: width,
              child: _statCard(
                'Nonaktif',
                statistik.nonaktif,
                Icons.pause_circle_outline,
                muted,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, int value, IconData icon, Color color) {
    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: color == darkGold ? const Color(0xFFF4EAD1) : sage,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: color, size: 22),
          ),

          const SizedBox(height: 12),

          Text(label, style: const TextStyle(color: muted, fontSize: 12)),

          const SizedBox(height: 6),

          Text(
            '$value',
            style: const TextStyle(
              fontSize: 27,
              color: forest,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // PENCARIAN DESTINASI
  // ==================================================

  Widget _buildSearch(TiketDestinasiProvider provider) {
    return Container(
      decoration: _cardDecoration(),

      child: TextField(
        controller: _searchController,
        enabled: !provider.loading,
        textInputAction: TextInputAction.search,

        onSubmitted: provider.cariDestinasi,

        decoration: InputDecoration(
          hintText: 'Cari nama destinasi...',

          prefixIcon: const Icon(Icons.search_rounded, color: emerald),

          suffixIcon: IconButton(
            tooltip: 'Cari destinasi',

            onPressed: provider.loading
                ? null
                : () {
                    provider.cariDestinasi(_searchController.text);
                  },

            icon: const Icon(Icons.arrow_forward_rounded, color: darkGold),
          ),

          filled: false,
          border: InputBorder.none,

          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
        ),
      ),
    );
  }

  // ==================================================
  // FILTER STATUS
  // ==================================================

  Widget _buildFilter(TiketDestinasiProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),

      decoration: _cardDecoration(),

      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: provider.filterStatus,
          isExpanded: true,
          dropdownColor: Colors.white,

          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: emerald),

          style: const TextStyle(
            color: forest,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),

          items: const [
            DropdownMenuItem(value: '', child: Text('Semua Status')),
            DropdownMenuItem(value: 'Draft', child: Text('Draft')),
            DropdownMenuItem(
              value: 'Dipublikasikan',
              child: Text('Dipublikasikan'),
            ),
            DropdownMenuItem(value: 'Nonaktif', child: Text('Nonaktif')),
          ],

          onChanged: provider.loading
              ? null
              : (value) {
                  if (value != null) {
                    provider.filterDestinasi(value);
                  }
                },
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 23,

          decoration: BoxDecoration(
            color: gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: forest,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // ==================================================
  // DAFTAR DESTINASI RESPONSIF
  // ==================================================

  Widget _buildDaftar(TiketDestinasiProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;

        final width = (constraints.maxWidth - ((columns - 1) * 16)) / columns;

        return Wrap(
          spacing: 16,
          runSpacing: 18,

          children: provider.daftar.map((destinasi) {
            return SizedBox(
              width: width,

              child: _buildKartuDestinasi(destinasi, provider),
            );
          }).toList(),
        );
      },
    );
  }

  // ==================================================
  // KARTU DESTINASI
  // ==================================================

  Widget _buildKartuDestinasi(
    TiketDestinasiModel destinasi,
    TiketDestinasiProvider provider,
  ) {
    return Container(
      decoration: _cardDecoration(),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Stack(
              children: [
                _FotoDestinasi(
                  key: ValueKey(destinasi.id),
                  destinasi: destinasi,
                  provider: provider,
                ),

                Positioned(right: 12, top: 12, child: _badgeStatus(destinasi)),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(18),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    destinasi.kategori ?? 'Kategori belum dilengkapi',

                    style: const TextStyle(
                      color: darkGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    destinasi.name,

                    style: const TextStyle(
                      color: forest,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: emerald,
                      ),

                      const SizedBox(width: 5),

                      Expanded(
                        child: Text(
                          destinasi.location ?? 'Lokasi belum dilengkapi',

                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 27),

                  const Text(
                    'Harga tiket',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    destinasi.hargaRupiah,
                    style: const TextStyle(
                      color: forest,
                      fontWeight: FontWeight.w800,
                      fontSize: 21,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(
                        destinasi.isActive
                            ? Icons.check_circle_outline
                            : Icons.pause_circle_outline,

                        color: destinasi.isActive ? emerald : muted,

                        size: 16,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        destinasi.isActive
                            ? 'Tiket Aktif'
                            : 'Tiket Tidak Aktif',

                        style: const TextStyle(color: muted, fontSize: 11),
                      ),

                      const Spacer(),

                      Text(
                        '${destinasi.schedulesCount ?? 0}'
                        ' jadwal',

                        style: const TextStyle(
                          color: emerald,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,

                    child: FilledButton.icon(
                      onPressed: () {
                        _bukaDetail(destinasi.id, provider);
                      },

                      style: FilledButton.styleFrom(
                        backgroundColor: forest,
                        foregroundColor: gold,

                        padding: const EdgeInsets.symmetric(vertical: 14),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      icon: const Icon(Icons.visibility_outlined, size: 18),

                      label: const Text(
                        'Lihat Detail',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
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
  // BADGE STATUS PUBLIKASI
  // ==================================================

  Widget _badgeStatus(TiketDestinasiModel destinasi) {
    final background = destinasi.isPublished
        ? sage
        : destinasi.isDraft
        ? const Color(0xFFF8EDD0)
        : const Color(0xFFF0F1EF);

    final color = destinasi.isPublished
        ? emerald
        : destinasi.isDraft
        ? darkGold
        : muted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(
            color: Color(0x20000000),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),

      child: Text(
        destinasi.statusPublikasi,

        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  // ==================================================
  // DETAIL DESTINASI
  // ==================================================

  Future<void> _bukaDetail(int id, TiketDestinasiProvider provider) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TiketDestinasiDetailPage(id: id, provider: provider),
      ),
    );

    if (!mounted) return;

    await provider.loadDestinasi(page: 1);
  }
  // ==================================================
  // PAGINATION
  // ==================================================

  Widget _buildPagination(TiketDestinasiProvider provider) {
    final pagination = provider.pagination;

    if (pagination == null ||
        pagination.lastPage <= 1 ||
        provider.error != null) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        IconButton(
          tooltip: 'Halaman sebelumnya',

          onPressed: pagination.currentPage > 1 && !provider.loading
              ? provider.halamanSebelumnya
              : null,

          icon: const Icon(Icons.chevron_left_rounded),
        ),

        Text(
          '${pagination.currentPage}'
          ' / ${pagination.lastPage}',

          style: const TextStyle(color: forest, fontWeight: FontWeight.w700),
        ),

        IconButton(
          tooltip: 'Halaman berikutnya',

          onPressed: pagination.hasMorePages && !provider.loading
              ? provider.halamanBerikutnya
              : null,

          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: _cardDecoration(),

      child: const Column(
        children: [
          Icon(Icons.location_off_outlined, color: emerald, size: 50),

          SizedBox(height: 15),

          Text(
            'Tidak ada destinasi',
            style: TextStyle(
              color: forest,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Belum ada destinasi yang sesuai '
            'dengan pencarian atau filter.',

            textAlign: TextAlign.center,

            style: TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError(TiketDestinasiProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),

      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: darkGold, size: 42),

          const SizedBox(height: 12),

          Text(
            provider.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted),
          ),

          const SizedBox(height: 15),

          FilledButton(
            onPressed: provider.refreshDestinasi,

            style: FilledButton.styleFrom(
              backgroundColor: forest,
              foregroundColor: gold,
            ),

            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// FOTO DESTINASI DARI REST API
// ==================================================

class _FotoDestinasi extends StatefulWidget {
  final TiketDestinasiModel destinasi;
  final TiketDestinasiProvider provider;

  const _FotoDestinasi({
    super.key,
    required this.destinasi,
    required this.provider,
  });

  @override
  State<_FotoDestinasi> createState() => _FotoDestinasiState();
}

class _FotoDestinasiState extends State<_FotoDestinasi> {
  Future<Uint8List>? _foto;

  @override
  void initState() {
    super.initState();
    _loadFoto();
  }

  @override
  void didUpdateWidget(covariant _FotoDestinasi oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.destinasi.id != widget.destinasi.id ||
        oldWidget.destinasi.updatedAt != widget.destinasi.updatedAt ||
        oldWidget.destinasi.hasFoto != widget.destinasi.hasFoto ||
        oldWidget.provider != widget.provider) {
      _loadFoto();
    }
  }

  void _loadFoto() {
    _foto = widget.destinasi.hasFoto
        ? widget.provider.ambilFoto(widget.destinasi.id)
        : null;
  }

  Widget _placeholder({bool error = false}) {
    return Container(
      height: 195,
      width: double.infinity,
      color: const Color(0xFFE5EFE8),

      child: Center(
        child: Icon(
          error ? Icons.broken_image_outlined : Icons.image_outlined,

          color: const Color(0xFF718078),
          size: 44,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_foto == null) {
      return _placeholder();
    }

    return FutureBuilder<Uint8List>(
      future: _foto,

      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            height: 195,
            color: const Color(0xFFE5EFE8),

            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF147D60)),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _placeholder(error: true);
        }

        return Image.memory(
          snapshot.data!,
          height: 195,
          width: double.infinity,
          fit: BoxFit.cover,

          errorBuilder: (context, error, stackTrace) {
            return _placeholder(error: true);
          },
        );
      },
    );
  }
}
