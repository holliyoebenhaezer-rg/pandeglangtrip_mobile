import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/destination_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/coupon_checkout_card.dart';
import '../../widgets/detail_sections.dart';
import '../payment/payment_screen.dart';
import '../ulasan/ulasan_publik_page.dart';

class DestinationDetailScreen extends StatefulWidget {
  final int destinationId;
  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  late Future<DestinationModel> _future;
  int? _selectedScheduleId;
  int _quantity = 1;
  bool _useCoupon = true;

  @override
  void initState() {
    super.initState();
    _future = context
        .read<CatalogProvider>()
        .fetchDestinationDetail(widget.destinationId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CouponProvider>().fetchMyCoupon();
    });
  }

  List<String> _parseFeatureTokens(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(RegExp(r'[\s,;|]+'))) {
      final cleaned = part.trim();
      if (cleaned.isEmpty) continue;
      final lower = cleaned.toLowerCase();
      if (seen.add(lower)) {
        result.add(cleaned[0].toUpperCase() + cleaned.substring(1));
      }
    }
    return result;
  }

  String _formatHours(DestinationScheduleModel sch) {
    final open = sch.openTime.length >= 5 ? sch.openTime.substring(0, 5) : sch.openTime;
    final close = sch.closeTime.length >= 5 ? sch.closeTime.substring(0, 5) : sch.closeTime;
    if (open.isNotEmpty && close.isNotEmpty) return '$open – $close WIB';
    return sch.label;
  }

  Future<void> _submitBooking(DestinationModel dest, int? appliedCouponId) async {
    if (_selectedScheduleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal jadwal kunjungan terlebih dahulu.')),
      );
      return;
    }

    final bookingProv = context.read<BookingProvider>();
    try {
      final booking = await bookingProv.createDestinationBooking(
        destinationId: dest.id,
        scheduleId: _selectedScheduleId!,
        quantity: _quantity,
        couponId: appliedCouponId,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaymentScreen(booking: booking),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<BookingProvider>().submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tiket Destinasi')),
      body: FutureBuilder<DestinationModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(snapshot.error?.toString() ?? 'Gagal memuat detail.'),
              ),
            );
          }

          final dest = snapshot.data!;
          final schedules = dest.schedules;
          if (_selectedScheduleId == null && schedules.isNotEmpty) {
            _selectedScheduleId = schedules.first.id;
          }
          final selectedSchedule = schedules
              .where((s) => s.id == _selectedScheduleId)
              .firstOrNull;
          final maxQty = selectedSchedule?.remainingQuota ?? 1;
          final double subtotal = dest.price * _quantity;
          final claimedCoupon = context.watch<CouponProvider>().activeClaimedCoupon;
          final couponEligible = claimedCoupon != null &&
              claimedCoupon
                  .checkEligibility(productType: 'destination', subtotal: subtotal)
                  .eligible;
          final bool applyCoupon = _useCoupon && couponEligible;
          final double discountAmount =
              applyCoupon ? claimedCoupon.calculateDiscount(subtotal) : 0.0;
          final double finalTotal =
              (subtotal - discountAmount).clamp(0.0, double.infinity);
          final featureTokens = (dest.features != null && dest.features!.trim().isNotEmpty)
              ? _parseFeatureTokens(dest.features!)
              : const <String>[];

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DetailHeroHeaderCard(
                      imageUrl: dest.imageUrl,
                      fallbackIcon: Icons.landscape_rounded,
                      badgeLabel: dest.category,
                      rating: dest.reviewsAvgRating,
                      title: dest.name,
                      metaItems: [
                        (Icons.location_on_outlined, dest.location),
                        if (dest.ownerBusiness != null)
                          (Icons.storefront_outlined, dest.ownerBusiness!),
                      ],
                      priceLabel: 'Harga Tiket',
                      price: dest.price,
                      unitLabel: '/ orang',
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const DetailSectionHeader(
                              icon: Icons.info_outline_rounded,
                              title: 'Tentang Destinasi',
                            ),
                            const SizedBox(height: 10),
                            Text(
                              dest.description,
                              style: const TextStyle(
                                height: 1.55,
                                color: AppColors.ink,
                                fontSize: 14,
                              ),
                            ),
                            if (featureTokens.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Fasilitas & Aktivitas',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: featureTokens
                                    .map(
                                      (token) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.mintSoft,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          token,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const DetailSectionHeader(
                              icon: Icons.calendar_month_outlined,
                              title: 'Pilih Jadwal Kunjungan',
                            ),
                            const SizedBox(height: 12),
                            if (schedules.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.pageBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Belum ada jadwal tersedia saat ini.',
                                  style: TextStyle(color: AppColors.secondaryText),
                                ),
                              )
                            else
                              Column(
                                children: schedules.map((sch) {
                                  final selected = sch.id == _selectedScheduleId;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: DetailScheduleOptionCard(
                                      selected: selected,
                                      title: AppFormatters.formatDate(sch.visitDate),
                                      subtitle: _formatHours(sch),
                                      remainingQuota: sch.remainingQuota,
                                      onTap: () {
                                        setState(() {
                                          _selectedScheduleId = sch.id;
                                          _quantity = 1;
                                        });
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (schedules.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const DetailSectionHeader(
                                icon: Icons.receipt_long_outlined,
                                title: 'Ringkasan Pemesanan',
                              ),
                              const SizedBox(height: 14),
                              DetailQuantityStepperRow(
                                label: 'Jumlah Tiket',
                                quantity: _quantity,
                                maxQuantity: maxQty,
                                onDecrement: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                                onIncrement: _quantity < maxQty
                                    ? () => setState(() => _quantity++)
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              CouponCheckoutCard(
                                productType: 'destination',
                                subtotal: subtotal,
                                useCoupon: _useCoupon,
                                onChanged: (val) => setState(() => _useCoupon = val),
                              ),
                              const SizedBox(height: 14),
                              DetailPriceBreakdown(
                                subtotal: subtotal,
                                couponCode: applyCoupon ? claimedCoupon.code : null,
                                discountAmount: discountAmount,
                                finalTotal: finalTotal,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: submitting
                                    ? null
                                    : () => _submitBooking(
                                          dest,
                                          applyCoupon ? claimedCoupon.id : null,
                                        ),
                                icon: const Icon(Icons.confirmation_num_outlined),
                                label: Text(
                                  submitting ? 'Membuat Pesanan...' : 'Pesan Tiket',
                                ),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => UlasanPublikPage(
                                idDestinasi: widget.destinationId,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.reviews_outlined),
                        label: const Text('Lihat Semua Ulasan Wisatawan'),
                      ),
                    ),
                    if (dest.reviews.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      DetailReviewsCard(reviews: dest.reviews),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
