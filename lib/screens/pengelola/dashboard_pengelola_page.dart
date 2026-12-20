import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:pandeglangtrip_mobile/providers/auth_provider.dart';
import 'package:pandeglangtrip_mobile/services/api_service.dart';
import 'package:pandeglangtrip_mobile/models/dashboard_pengelola_model.dart';
import 'package:pandeglangtrip_mobile/providers/dashboard_pengelola_provider.dart';

import 'package:pandeglangtrip_mobile/screens/pengelola/tiket_destinasi_page.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/jadwal_tiket_page.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/tanggapan_ulasan_page.dart';

class DashboardPengelolaPage extends StatelessWidget {
  const DashboardPengelolaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          DashboardPengelolaProvider(context.read<ApiService>())
            ..loadDashboard(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  int _tabAktif = 0;

  Future<void> _pilihTab(int index) async {
    if (!mounted || index == _tabAktif) return;

    setState(() {
      _tabAktif = index;
    });

    if (index == 0) {
      await context.read<DashboardPengelolaProvider>().refreshDashboard();
    }
  }

  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  String _formatRupiah(double value) {
    final angka = value.round().toString();

    final hasil = angka.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );

    return 'Rp $hasil';
  }

  String _tanggalSekarang() {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final sekarang = DateTime.now();

    return '${sekarang.day} '
        '${bulan[sekarang.month - 1]} '
        '${sekarang.year}';
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFE3E7DF)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10103C32),
          blurRadius: 22,
          offset: Offset(0, 8),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _tabAktif == 0,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _tabAktif != 0) {
          _pilihTab(0);
        }
      },

      child: Scaffold(
        backgroundColor: ivory,

        body: switch (_tabAktif) {
          1 => const TiketDestinasiPage(),
          2 => const JadwalTiketPage(),
          3 => const TanggapanUlasanPage(),
          _ => _buildDashboard(context),
        },

        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,

          backgroundColor: forest,

          currentIndex: _tabAktif,

          selectedItemColor: gold,
          unselectedItemColor: Colors.white70,

          selectedFontSize: 11,
          unselectedFontSize: 11,

          elevation: 10,

          onTap: _pilihTab,

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined),
              label: 'Tiket',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Jadwal',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.forum_outlined),
              label: 'Ulasan',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final provider = context.watch<DashboardPengelolaProvider>();

    final nama = auth.user?.name ?? 'Pengelola';

    return Scaffold(
      backgroundColor: ivory,

      drawer: _buildDrawer(context, nama),

      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              tooltip: 'Buka navigasi',
              icon: const Icon(Icons.menu_rounded, color: gold, size: 27),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        backgroundColor: forest,
        foregroundColor: gold,
        elevation: 0,
        titleSpacing: 20,

        title: const Row(
          children: [
            Icon(Icons.explore_outlined, color: gold),
            SizedBox(width: 9),
            Text(
              'PandeglangTrip.',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout_rounded, color: gold),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: emerald,
          onRefresh: provider.refreshDashboard,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),

                    _buildHero(nama),
                    const SizedBox(height: 26),

                    if (provider.loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Center(
                          child: CircularProgressIndicator(color: emerald),
                        ),
                      )
                    else if (provider.error != null)
                      _buildError(provider.error!, provider.refreshDashboard)
                    else if (provider.dashboard != null)
                      _buildDashboardContent(context, provider.dashboard!),

                    const SizedBox(height: 28),

                    const Text(
                      'PandeglangTrip \u2022 Ruang Pengelola',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 11),
                    ),

                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================================================
  // HEADER DASHBOARD
  // ==================================================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard Pengelola',
          style: TextStyle(
            fontSize: 27,
            color: forest,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),

        const SizedBox(height: 9),

        Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: darkGold,
            ),

            const SizedBox(width: 7),

            Text(
              _tanggalSekarang(),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  // ==================================================
  // KARTU SELAMAT DATANG
  // ==================================================

  Widget _buildHero(String nama) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3027), Color(0xFF145B46), Color(0xFF208167)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(28),

        border: Border.all(color: gold, width: 0.8),

        boxShadow: const [
          BoxShadow(
            color: Color(0x40103C32),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),

        child: Stack(
          children: [
            Positioned(
              right: -65,
              top: -75,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x30DCC078), width: 24),
                ),
              ),
            ),

            Positioned(
              right: -20,
              bottom: -100,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x0FFFFFFF),
                  border: Border.all(color: const Color(0x20DCC078)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(25),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Container(
                    width: 54,
                    height: 54,

                    decoration: BoxDecoration(
                      color: const Color(0x20FFFFFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x60DCC078)),
                    ),

                    child: const Icon(
                      Icons.badge_outlined,
                      color: gold,
                      size: 29,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Selamat datang,',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    nama,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 13),

                  const Text(
                    'Pantau penjualan tiket, jadwal '
                    'operasional, dan ulasan destinasi '
                    'wisata Anda.',
                    style: TextStyle(
                      color: Color(0xFFD4E6DC),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),

                    decoration: BoxDecoration(
                      color: const Color(0x20FFFFFF),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_outlined, color: gold, size: 17),
                        SizedBox(width: 7),
                        Text(
                          'Akun Pengelola',
                          style: TextStyle(
                            color: gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
  // ISI UTAMA DASHBOARD
  // ==================================================

  Widget _buildDashboardContent(
    BuildContext context,
    DashboardPengelolaModel data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _sectionTitle('Ringkasan Performa'),

        const SizedBox(height: 15),

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 760
                ? 4
                : constraints.maxWidth >= 320
                ? 2
                : 1;

            final width =
                (constraints.maxWidth - ((columns - 1) * 12)) / columns;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: _statCard(
                    icon: Icons.wallet_outlined,
                    label: 'Total Pendapatan',
                    value: _formatRupiah(data.pendapatan),
                    description: 'Pemesanan dibayar',
                    highlight: true,
                  ),
                ),

                SizedBox(
                  width: width,
                  child: _statCard(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Tiket Terjual',
                    value: '${data.tiketTerjual}',
                    description: 'Total tiket dibayar',
                  ),
                ),

                SizedBox(
                  width: width,
                  child: _statCard(
                    icon: Icons.location_on_outlined,
                    label: 'Destinasi Aktif',
                    value: '${data.destinasiAktif}',
                    description: 'Tersedia untuk wisatawan',
                  ),
                ),

                SizedBox(
                  width: width,
                  child: _statCard(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Total Pemesanan',
                    value: '${data.totalPemesanan}',
                    description: 'Seluruh transaksi',
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        _buildGrafik(data.grafikPenjualan),

        const SizedBox(height: 20),

        _buildStatusDestinasi(data),

        const SizedBox(height: 20),

        _buildRingkasanJadwal(data),

        const SizedBox(height: 20),

        _buildRingkasanUlasan(data),
      ],
    );
  }

  // ==================================================
  // JUDUL BAGIAN
  // ==================================================

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: gold,
            borderRadius: BorderRadius.circular(6),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: forest,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // ==================================================
  // KARTU STATISTIK
  // ==================================================

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required String description,
    bool highlight = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 182),

      decoration: _panelDecoration().copyWith(
        border: Border.all(color: highlight ? gold : const Color(0xFFE3E7DF)),
      ),

      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: highlight ? const Color(0xFFF5ECD5) : sage,

              borderRadius: BorderRadius.circular(13),
            ),

            child: Icon(icon, color: highlight ? darkGold : emerald, size: 23),
          ),

          const SizedBox(height: 15),

          Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            style: const TextStyle(
              color: forest,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            description,
            style: const TextStyle(color: muted, fontSize: 10.5, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // GRAFIK PENJUALAN TUJUH HARI
  // ==================================================

  Widget _buildGrafik(List<PenjualanHarian> grafik) {
    final maksimum = grafik.fold<int>(
      0,
      (nilai, item) => item.jumlah > nilai ? item.jumlah : nilai,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _sectionTitle('Grafik Penjualan'),

          const SizedBox(height: 6),

          const Text(
            'Penjualan tiket tujuh hari terakhir',
            style: TextStyle(color: muted, fontSize: 12),
          ),

          const SizedBox(height: 24),

          if (grafik.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Data grafik belum tersedia.',
                  style: TextStyle(color: muted),
                ),
              ),
            )
          else
            SizedBox(
              height: 155,

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,

                children: grafik.map((item) {
                  final tinggi = maksimum == 0
                      ? 0.0
                      : (item.jumlah / maksimum) * 95.0;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,

                        children: [
                          Text(
                            '${item.jumlah}',
                            style: const TextStyle(
                              color: forest,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Container(
                            height: tinggi,
                            width: 24,

                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [gold, emerald],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),

                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),

                          Container(height: 1, color: const Color(0xFFCAD8CE)),

                          const SizedBox(height: 9),

                          Text(
                            item.label,
                            style: const TextStyle(color: muted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          if (grafik.isNotEmpty && maksimum == 0)
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Center(
                child: Text(
                  'Belum ada penjualan tiket.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==================================================
  // STATUS DESTINASI
  // ==================================================

  Widget _buildStatusDestinasi(DashboardPengelolaModel data) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),

      child: Column(
        children: [
          _sectionTitle('Status Destinasi'),

          const SizedBox(height: 20),

          _summaryRow(
            Icons.map_outlined,
            'Total Destinasi',
            '${data.totalDestinasi}',
            emerald,
          ),

          const Divider(height: 24),

          _summaryRow(
            Icons.check_circle_outline,
            'Dipublikasikan',
            '${data.destinasiAktif}',
            emerald,
          ),

          const Divider(height: 24),

          _summaryRow(
            Icons.edit_note_rounded,
            'Draft',
            '${data.draft}',
            darkGold,
          ),

          const Divider(height: 24),

          _summaryRow(
            Icons.pause_circle_outline,
            'Nonaktif',
            '${data.nonaktif}',
            muted,
          ),
        ],
      ),
    );
  }

  // ==================================================
  // RINGKASAN JADWAL DAN KUOTA
  // ==================================================

  Widget _buildRingkasanJadwal(DashboardPengelolaModel data) {
    final rasio = data.totalKuota > 0
        ? (data.sisaKuota / data.totalKuota).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _sectionTitle('Jadwal & Kuota'),

          const SizedBox(height: 20),

          _summaryRow(
            Icons.calendar_month_outlined,
            'Jadwal Aktif',
            '${data.totalJadwal}',
            emerald,
          ),

          const Divider(height: 24),

          _summaryRow(
            Icons.groups_outlined,
            'Total Kuota',
            '${data.totalKuota}',
            emerald,
          ),

          const Divider(height: 24),

          _summaryRow(
            Icons.event_available_outlined,
            'Sisa Kuota',
            '${data.sisaKuota}',
            darkGold,
          ),

          const SizedBox(height: 24),

          const Text(
            'Ketersediaan kuota',
            style: TextStyle(fontSize: 12, color: muted),
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: rasio,
              minHeight: 9,
              backgroundColor: sage,
              color: emerald,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            data.totalKuota == 0
                ? 'Belum ada kuota yang tersedia.'
                : '${(rasio * 100).toStringAsFixed(1)}%'
                      ' kuota tersisa',

            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // RINGKASAN ULASAN
  // ==================================================

  Widget _buildRingkasanUlasan(DashboardPengelolaModel data) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _sectionTitle('Ulasan Wisata'),

          const SizedBox(height: 20),

          _summaryRow(
            Icons.chat_bubble_outline,
            'Total Ulasan',
            '${data.totalUlasan}',
            emerald,
          ),

          const Divider(height: 24),

          Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: const Color(0xFFF5ECD5),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.star_rounded,
                  color: darkGold,
                  size: 30,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Text(
                  'Rata-rata Rating',
                  style: TextStyle(color: forest, fontWeight: FontWeight.w600),
                ),
              ),

              Text(
                data.totalUlasan == 0
                    ? '\u2014'
                    : '${data.rataRataRating.toStringAsFixed(1)}/5',

                style: const TextStyle(
                  color: darkGold,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          if (data.totalUlasan == 0)
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Text(
                'Belum ada ulasan dari wisatawan.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  // ==================================================
  // BARIS RINGKASAN DATA
  // ==================================================

  Widget _summaryRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,

          decoration: BoxDecoration(
            color: sage,
            borderRadius: BorderRadius.circular(11),
          ),

          child: Icon(icon, color: color, size: 21),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: forest,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
  // ==================================================
  // SIDEBAR NAVIGASI PENGELOLA
  // ==================================================

  Widget _buildDrawer(BuildContext context, String nama) {
    return Drawer(
      backgroundColor: forest,
      width: 285,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(26)),
      ),

      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                const Icon(Icons.explore_outlined, color: gold, size: 28),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    'PandeglangTrip.',
                    style: TextStyle(
                      color: gold,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded, color: gold),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF296651), Color(0xFF174739)],
                ),

                borderRadius: BorderRadius.circular(18),

                border: Border.all(color: const Color(0x50DCC078)),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: gold,

                    child: Icon(Icons.person_outline, color: forest, size: 28),
                  ),

                  const SizedBox(height: 13),

                  Text(
                    nama,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Pengelola Wisata',
                    style: TextStyle(color: gold, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'RUANG PENGELOLA',
              style: TextStyle(
                color: Color(0xFFAAC6B8),
                fontSize: 11,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 15),

            _drawerItem(
              context: context,
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              active: true,
            ),

            _drawerItem(
              context: context,
              icon: Icons.confirmation_number_outlined,
              title: 'Kelola Tiket Destinasi',
            ),

            _drawerItem(
              context: context,
              icon: Icons.calendar_month_outlined,
              title: 'Kelola Jadwal Tiket',
            ),

            _drawerItem(
              context: context,
              icon: Icons.forum_outlined,
              title: 'Tanggapan Ulasan',
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    bool active = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),

        tileColor: active ? const Color(0xFF28604E) : Colors.transparent,

        leading: Icon(icon, color: gold),

        title: Text(
          title,
          style: TextStyle(
            color: active ? gold : Colors.white,
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),

        trailing: active ? const Icon(Icons.chevron_right, color: gold) : null,

        onTap: () async {
          final navigator = Navigator.of(context);

          // Menutup sidebar
          navigator.pop();

          final index = switch (title) {
            'Dashboard' => 0,
            'Kelola Tiket Destinasi' => 1,
            'Kelola Jadwal Tiket' => 2,
            'Tanggapan Ulasan' => 3,
            _ => null,
          };

          if (index != null) {
            await _pilihTab(index);
            return;
          }

          if (!active && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Halaman $title belum tersedia.'),
                backgroundColor: forest,
              ),
            );
          }
        },
      ),
    );
  }
  // ==================================================
  // PENANGANAN ERROR
  // ==================================================

  Widget _buildError(String message, Future<void> Function() retry) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _panelDecoration(),

      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 42, color: darkGold),

          const SizedBox(height: 14),

          const Text(
            'Dashboard belum dapat dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: forest,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, height: 1.5),
          ),

          const SizedBox(height: 17),

          FilledButton.icon(
            onPressed: retry,

            style: FilledButton.styleFrom(
              backgroundColor: emerald,
              foregroundColor: Colors.white,
            ),

            icon: const Icon(Icons.refresh),

            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
