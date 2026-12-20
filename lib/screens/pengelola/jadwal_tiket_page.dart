import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/jadwal_tiket_model.dart';
import 'package:pandeglangtrip_mobile/providers/jadwal_tiket_provider.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/jadwal_tiket_periode_page.dart';

class JadwalTiketPage extends StatelessWidget {
  const JadwalTiketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          JadwalTiketProvider(context.read<ApiService>())..loadDestinasi(),
      child: const _JadwalTiketView(),
    );
  }
}

class _JadwalTiketView extends StatelessWidget {
  const _JadwalTiketView();

  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const ivory = Color(0xFFF7F6F0);
  static const muted = Color(0xFF718078);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JadwalTiketProvider>();

    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,
        title: const Text(
          'Kelola Jadwal Tiket',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: emerald,
          onRefresh: provider.refreshDestinasi,

          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _buildHeader(provider.totalDestinasi),

                      const SizedBox(height: 24),

                      const Text(
                        'Pilih Destinasi Wisata',
                        style: TextStyle(
                          fontSize: 21,
                          color: forest,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Atur jadwal operasional dan kuota tiket '
                        'destinasi Anda.',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      if (provider.loading)
                        const Padding(
                          padding: EdgeInsets.all(35),
                          child: Center(
                            child: CircularProgressIndicator(color: emerald),
                          ),
                        )
                      else if (provider.error != null)
                        _buildError(provider)
                      else if (provider.daftarDestinasi.isEmpty)
                        _buildEmpty()
                      else ...[
                        _buildDaftar(provider),

                        const SizedBox(height: 20),

                        if (provider.lastPage > 1) _buildPagination(provider),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int total) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [forest, emerald]),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24103C32),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.calendar_month_outlined, color: gold, size: 32),

          const SizedBox(height: 14),

          const Text(
            'Total Destinasi Anda',
            style: TextStyle(color: gold, fontWeight: FontWeight.w600),
          ),

          Text(
            '$total',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),

          const Text(
            'Destinasi yang dapat dikelola jadwalnya',
            style: TextStyle(color: Color(0xFFD4EBE0), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDaftar(JadwalTiketProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 3
            : constraints.maxWidth >= 570
            ? 2
            : 1;

        const spacing = 14.0;

        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: provider.daftarDestinasi.map((destinasi) {
            return SizedBox(
              width: width,

              child: _JadwalDestinasiCard(
                key: ValueKey(destinasi.id),
                destinasi: destinasi,
                provider: provider,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPagination(JadwalTiketProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: provider.currentPage > 1
              ? provider.halamanSebelumnya
              : null,
          icon: const Icon(Icons.chevron_left),
        ),

        Text(
          '${provider.currentPage} / ${provider.lastPage}',
          style: const TextStyle(color: forest, fontWeight: FontWeight.bold),
        ),

        IconButton(
          onPressed: provider.currentPage < provider.lastPage
              ? provider.halamanBerikutnya
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildError(JadwalTiketProvider provider) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, color: emerald, size: 42),

            const SizedBox(height: 12),

            Text(provider.error!, textAlign: TextAlign.center),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: provider.refreshDestinasi,
              child: const Text('Coba Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Card(
      color: Colors.white,

      child: Padding(
        padding: EdgeInsets.all(30),

        child: Column(
          children: [
            Icon(Icons.location_off_outlined, color: emerald, size: 46),

            SizedBox(height: 12),

            Text(
              'Belum ada destinasi',
              style: TextStyle(fontWeight: FontWeight.bold, color: forest),
            ),

            SizedBox(height: 6),

            Text(
              'Tambahkan destinasi melalui menu '
              'Kelola Tiket Destinasi terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _JadwalDestinasiCard extends StatefulWidget {
  final JadwalDestinasiModel destinasi;
  final JadwalTiketProvider provider;

  const _JadwalDestinasiCard({
    super.key,
    required this.destinasi,
    required this.provider,
  });

  @override
  State<_JadwalDestinasiCard> createState() => _JadwalDestinasiCardState();
}

class _JadwalDestinasiCardState extends State<_JadwalDestinasiCard> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  Future<Uint8List>? _foto;

  @override
  void initState() {
    super.initState();

    if (widget.destinasi.hasFoto) {
      _foto = widget.provider.ambilFoto(widget.destinasi.id);
    }
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: sage,
      child: Center(
        child: Icon(Icons.landscape_outlined, size: 48, color: muted),
      ),
    );
  }

  Widget _buildFoto() {
    if (_foto == null) {
      return _placeholder();
    }

    return FutureBuilder<Uint8List>(
      future: _foto,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image.memory(
            snapshot.data!,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (_, _, _) => _placeholder(),
          );
        }

        return _placeholder();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinasi = widget.destinasi;

    final Color statusColor;

    switch (destinasi.statusPublikasi) {
      case 'Dipublikasikan':
        statusColor = emerald;
        break;

      case 'Nonaktif':
        statusColor = muted;
        break;

      default:
        statusColor = const Color(0xFF947021);
    }

    return Container(
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: const Color(0xFFE0E8E1)),

        boxShadow: const [
          BoxShadow(
            color: Color(0x14103C32),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          SizedBox(
            height: 165,

            child: Stack(
              fit: StackFit.expand,

              children: [
                _buildFoto(),

                Positioned(
                  top: 12,
                  right: 12,

                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),

                    child: Text(
                      destinasi.statusPublikasi,

                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Text(
                  destinasi.kategori ?? 'Destinasi Wisata',

                  style: const TextStyle(
                    color: Color(0xFF947021),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  destinasi.name,

                  style: const TextStyle(
                    fontSize: 20,
                    color: forest,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: emerald,
                      size: 16,
                    ),

                    const SizedBox(width: 6),

                    Expanded(
                      child: Text(
                        destinasi.location ?? 'Lokasi belum dilengkapi',

                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(15),

                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8F5),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: emerald,
                            size: 17,
                          ),

                          const SizedBox(width: 7),

                          const Expanded(child: Text('Jadwal Tersimpan')),

                          Text(
                            '${destinasi.jumlahJadwal} jadwal',
                            style: const TextStyle(
                              color: forest,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 9),

                      Text(
                        destinasi.jumlahJadwal == 0
                            ? 'Belum memiliki jadwal operasional.'
                            : 'Jadwal dapat dikelola berdasarkan '
                                  'periode tanggal.',

                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: forest,
                    foregroundColor: gold,

                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),

                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => JadwalTiketPeriodePage(
                          idDestinasi: destinasi.id,
                          provider: widget.provider,
                        ),
                      ),
                    );

                    if (mounted) {
                      await widget.provider.refreshDestinasi();
                    }
                  },

                  icon: const Icon(Icons.calendar_month_outlined),

                  label: const Text(
                    'Kelola Jadwal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
