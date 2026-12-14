import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/travel_cards.dart';
import '../deals/deals_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final couponProv = context.watch<CouponProvider>();
    final activeDealsCount = couponProv.deals.where((d) => d.isClaimable).length;

    return Scaffold(
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          IconButton(
            tooltip: 'Deals & Kupon Diskon',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DealsScreen()),
              );
            },
            icon: const Icon(Icons.local_offer_outlined, color: AppColors.accent),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            catalog.fetchDestinations(),
            catalog.fetchTours(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Hero section (mirroring index.blade.php .hero)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [AppColors.heroOverlay, AppColors.heroBg],
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: Colors.white, size: 15),
                      SizedBox(width: 6),
                      EyebrowLabel('PANDEGLANG, BANTEN', color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 14),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                      children: [
                        TextSpan(text: 'Lebih dekat\ndengan alam.\n'),
                        TextSpan(
                          text: 'Lebih banyak cerita.',
                          style: TextStyle(color: AppColors.gold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pantai yang tenang, petualangan hijau, dan pengalaman lokal. Semua menunggu untuk Anda jelajahi.',
                    style: TextStyle(
                      color: Color(0xFFD9E8DF),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => onNavigateTab(1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.warning,
                      foregroundColor: AppColors.ink,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(Icons.north_east, size: 18),
                    label: const Text(
                      'Temukan perjalanan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: Colors.white70,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Pilihan lokal  ·  Jadwal yang mudah dipilih',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Feature strip (mirroring .feature-strip)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8E4)),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FeatureRow(
                    icon: Icons.map_outlined,
                    label: 'Pilihan destinasi lokal',
                  ),
                  SizedBox(height: 8),
                  _FeatureRow(
                    icon: Icons.event_available_outlined,
                    label: 'Jadwal & kuota jelas',
                  ),
                  SizedBox(height: 8),
                  _FeatureRow(
                    icon: Icons.favorite_border,
                    label: 'Pengalaman berkesan',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Promo Banner: Deals & Kupon Diskon (FK-06)
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DealsScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.accent.withAlpha(65)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_offer_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const EyebrowLabel('DEALS & KUPON DISKON'),
                          const SizedBox(height: 2),
                          Text(
                            activeDealsCount > 0
                                ? '$activeDealsCount promo kupon tersedia untuk diklaim'
                                : 'Lihat promo & klaim kupon liburan Anda',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.accent),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Section: Destinasi pilihan
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EyebrowLabel('MULAI DARI SINI'),
                      SizedBox(height: 4),
                      Text(
                        'Tempat untuk melepas penat',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pilih destinasi dan tentukan hari terbaik Anda.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigateTab(1),
                  child: const Text('Semua destinasi →'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (catalog.loadingDestinations && catalog.destinations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (catalog.destinations.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Destinasi segera hadir.'),
                ),
              )
            else
              ...catalog.destinations.take(3).map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TravelDestinationCard(item: d),
                    ),
                  ),

            const SizedBox(height: 16),

            // Section: Paket wisata
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EyebrowLabel('PERJALANAN PILIHAN'),
                      SizedBox(height: 4),
                      Text(
                        'Petualangan, sudah direncanakan',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Jelajahi lebih jauh bersama pemandu lokal.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigateTab(2),
                  child: const Text('Semua paket →'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (catalog.loadingTours && catalog.tours.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (catalog.tours.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Paket wisata segera hadir.'),
                ),
              )
            else
              ...catalog.tours.take(3).map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TravelTourCard(item: t),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
