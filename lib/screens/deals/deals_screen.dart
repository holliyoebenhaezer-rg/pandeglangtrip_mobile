import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/coupon_model.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/brand_widgets.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<CouponProvider>();
      prov.fetchDeals();
      prov.fetchMyCoupon();
    });
  }

  Future<void> _handleClaim(CouponModel coupon) async {
    final prov = context.read<CouponProvider>();
    try {
      await prov.claimCoupon(coupon.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accent,
          content: Text('Kupon ${coupon.code} berhasil diklaim dan siap digunakan!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CouponProvider>();
    final deals = prov.filteredDeals;
    final activeCoupon = prov.activeClaimedCoupon;

    const filters = [
      ('ALL', 'Semua'),
      ('DESTINATION', 'Tiket Destinasi'),
      ('TOUR', 'Paket Tur'),
      ('PAYMENT_ONLY', 'Kanal Khusus'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Deals & Kupon Diskon')),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([prov.fetchDeals(), prov.fetchMyCoupon()]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [AppColors.heroOverlay, AppColors.heroBg],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowLabel('PROMO WISATA PANDEGLANG', color: AppColors.gold),
                  SizedBox(height: 6),
                  Text(
                    'Klaim Kupon Deals Perjalanan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Klaim kupon sebelum memesan tiket destinasi atau paket tur untuk potongan harga otomatis.',
                    style: TextStyle(color: Color(0xFFD9E8DF), fontSize: 13),
                  ),
                ],
              ),
            ),
            if (activeCoupon != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.accent.withAlpha(80)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_outlined, color: AppColors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kupon Saya Aktif: ${activeCoupon.code}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            '${activeCoupon.discountLabel} · Siap digunakan saat checkout.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.accentDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filters.map((item) {
                  final selected = prov.selectedFilter == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: selected,
                      onSelected: (_) => prov.setFilter(item.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (prov.loading && deals.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (deals.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Belum ada kupon deals tersedia pada kategori ini.'),
                  ),
                ),
              )
            else
              ...deals.map(
                (coupon) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CouponDealCard(
                    coupon: coupon,
                    claiming: prov.claimingId == coupon.id,
                    onClaim: () => _handleClaim(coupon),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CouponDealCard extends StatelessWidget {
  final CouponModel coupon;
  final bool claiming;
  final VoidCallback onClaim;

  const _CouponDealCard({
    required this.coupon,
    required this.claiming,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = coupon.remainingQuota <= 0;
    final bool canPressClaim =
        !claiming && !outOfStock && coupon.isClaimable && !coupon.isClaimedByUser;

    String badgeText = 'Tersedia';
    Color badgeBg = AppColors.mintSoft;
    Color badgeFg = AppColors.accentDark;

    if (outOfStock) {
      badgeText = 'Kuota Habis';
      badgeBg = Colors.red.shade50;
      badgeFg = Colors.red.shade700;
    } else if (coupon.isNearlyOut) {
      badgeText = 'Hampir Habis!';
      badgeBg = const Color(0xFFFFF3CD);
      badgeFg = const Color(0xFF946200);
    }

    String buttonLabel = 'Klaim';
    if (claiming) {
      buttonLabel = 'Mengklaim...';
    } else if (coupon.isUsedByUser) {
      buttonLabel = 'Sudah Terpakai';
    } else if (coupon.isClaimedReady) {
      buttonLabel = 'Sudah Diklaim';
    } else if (outOfStock) {
      buttonLabel = 'Kuota Habis';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    coupon.code,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: badgeFg,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  coupon.discountLabel,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              coupon.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            if (coupon.terms != null && coupon.terms!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                coupon.terms!,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.secondaryText,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _SpecTag(
                  icon: Icons.payments_outlined,
                  text: coupon.minTransaction > 0
                      ? 'Min. ${AppFormatters.rupiah(coupon.minTransaction)}'
                      : 'Tanpa min. transaksi',
                ),
                _SpecTag(
                  icon: Icons.account_balance_wallet_outlined,
                  text: coupon.paymentMethod != null
                      ? 'Khusus ${coupon.paymentMethod}'
                      : 'Semua Metode',
                ),
                _SpecTag(
                  icon: Icons.category_outlined,
                  text: coupon.appliesToLabel,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: coupon.quotaProgress,
                          minHeight: 7,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            outOfStock ? Colors.red.shade400 : AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tersisa ${coupon.remainingQuota} dari ${coupon.quota} kuota',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                FilledButton(
                  onPressed: canPressClaim ? onClaim : null,
                  child: Text(buttonLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SpecTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.pageBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
