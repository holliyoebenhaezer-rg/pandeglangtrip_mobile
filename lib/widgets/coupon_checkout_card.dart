import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/coupon_model.dart';
import '../providers/coupon_provider.dart';
import '../screens/deals/deals_screen.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Kartu pemilih kupon Deals pada halaman checkout Destinasi & Paket Tur.
class CouponCheckoutCard extends StatelessWidget {
  final String productType; // 'destination' | 'tour'
  final double subtotal;
  final bool useCoupon;
  final ValueChanged<bool> onChanged;

  const CouponCheckoutCard({
    super.key,
    required this.productType,
    required this.subtotal,
    required this.useCoupon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final couponProv = context.watch<CouponProvider>();
    final CouponModel? claimed = couponProv.activeClaimedCoupon;

    if (claimed == null) {
      return Card(
        color: AppColors.sageNote,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.local_offer_outlined, color: AppColors.accent),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Punya Kode Promo atau Deals?',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Klaim kupon diskon sebelum memesan untuk hemat biaya perjalanan.',
                      style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DealsScreen()),
                  );
                },
                child: const Text('Lihat Deals'),
              ),
            ],
          ),
        ),
      );
    }

    final eligibility = claimed.checkEligibility(
      productType: productType,
      subtotal: subtotal,
    );
    final discount = eligibility.eligible ? claimed.calculateDiscount(subtotal) : 0.0;

    return Card(
      color: eligibility.eligible ? AppColors.mintSoft : AppColors.sageNote,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.confirmation_num_outlined, color: AppColors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${claimed.code} · ${claimed.discountLabel}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        claimed.title,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: eligibility.eligible && useCoupon,
                  activeTrackColor: AppColors.accent,
                  onChanged: eligibility.eligible ? onChanged : null,
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (!eligibility.eligible)
              Text(
                eligibility.reason ?? 'Syarat kupon belum terpenuhi.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              )
            else ...[
              Text(
                useCoupon
                    ? 'Potongan aktif: -${AppFormatters.rupiah(discount)}'
                    : 'Aktifkan sakelar untuk memakai kupon ini.',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentDark,
                ),
              ),
              if (claimed.paymentMethod != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Berlaku khusus pembayaran via ${claimed.paymentMethod!.replaceAll('_', ' ')}.',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
