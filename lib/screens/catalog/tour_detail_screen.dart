import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/tour_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/coupon_checkout_card.dart';
import '../../widgets/detail_sections.dart';
import '../payment/payment_screen.dart';

class TourDetailScreen extends StatefulWidget {
  final int tourId;
  const TourDetailScreen({super.key, required this.tourId});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  late Future<TourModel> _future;
  int? _selectedScheduleId;
  int _quantity = 1;
  bool _useCoupon = true;

  @override
  void initState() {
    super.initState();
    _future = context.read<CatalogProvider>().fetchTourDetail(widget.tourId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CouponProvider>().fetchMyCoupon();
    });
  }

  String _formatDateRange(TourScheduleModel sch) {
    final start = AppFormatters.formatDate(sch.startDate);
    if (sch.endDate != null && sch.endDate!.isNotEmpty && sch.endDate != sch.startDate) {
      return '$start – ${AppFormatters.formatDate(sch.endDate)}';
    }
    return start;
  }

  String _formatDepartureTime(TourScheduleModel sch) {
    if (sch.departureTime.length >= 5) {
      return 'Berangkat pukul ${sch.departureTime.substring(0, 5)} WIB';
    }
    return sch.label;
  }

  Future<void> _submitBooking(TourModel tour, int? appliedCouponId) async {
    if (_selectedScheduleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jadwal keberangkatan paket tur terlebih dahulu.')),
      );
      return;
    }

    final bookingProv = context.read<BookingProvider>();
    try {
      final booking = await bookingProv.createTourBooking(
        tourId: tour.id,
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
      appBar: AppBar(title: const Text('Detail Paket Tur')),
      body: FutureBuilder<TourModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(snapshot.error?.toString() ?? 'Gagal memuat detail paket tur.'),
              ),
            );
          }

          final tour = snapshot.data!;
          final schedules = tour.schedules;
          if (_selectedScheduleId == null && schedules.isNotEmpty) {
            _selectedScheduleId = schedules.first.id;
          }
          final selectedSchedule = schedules
              .where((s) => s.id == _selectedScheduleId)
              .firstOrNull;
          final maxQty = selectedSchedule?.remainingQuota ?? 1;
          final double subtotal = tour.price * _quantity;
          final claimedCoupon = context.watch<CouponProvider>().activeClaimedCoupon;
          final couponEligible = claimedCoupon != null &&
              claimedCoupon
                  .checkEligibility(productType: 'tour', subtotal: subtotal)
                  .eligible;
          final bool applyCoupon = _useCoupon && couponEligible;
          final double discountAmount =
              applyCoupon ? claimedCoupon.calculateDiscount(subtotal) : 0.0;
          final double finalTotal =
              (subtotal - discountAmount).clamp(0.0, double.infinity);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DetailHeroHeaderCard(
                      imageUrl: tour.imageUrl,
                      fallbackIcon: Icons.map_rounded,
                      badgeLabel: tour.duration,
                      badgeIcon: Icons.schedule_rounded,
                      rating: tour.reviewsAvgRating,
                      title: tour.name,
                      metaItems: [
                        (Icons.badge_outlined, 'Pemandu: ${tour.guideName}'),
                        if (tour.ownerBusiness != null)
                          (Icons.storefront_outlined, tour.ownerBusiness!),
                      ],
                      priceLabel: 'Harga Paket',
                      price: tour.price,
                      unitLabel: '/ peserta',
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const DetailSectionHeader(
                              icon: Icons.explore_outlined,
                              title: 'Tentang Paket Tur',
                            ),
                            const SizedBox(height: 10),
                            Text(
                              tour.description,
                              style: const TextStyle(
                                height: 1.55,
                                color: AppColors.ink,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.pageBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.route_outlined, size: 17, color: AppColors.accent),
                                      SizedBox(width: 6),
                                      Text(
                                        'Rencana Perjalanan',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    tour.itinerary,
                                    style: const TextStyle(
                                      height: 1.6,
                                      fontSize: 13.5,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                              title: 'Pilih Jadwal Keberangkatan',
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
                                  'Belum ada jadwal tur tersedia.',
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
                                      title: _formatDateRange(sch),
                                      subtitle: _formatDepartureTime(sch),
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
                                label: 'Jumlah Peserta',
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
                                productType: 'tour',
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
                                          tour,
                                          applyCoupon ? claimedCoupon.id : null,
                                        ),
                                icon: const Icon(Icons.hiking_outlined),
                                label: Text(
                                  submitting ? 'Membuat Pesanan...' : 'Pesan Paket Tur',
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
                    if (tour.reviews.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      DetailReviewsCard(reviews: tour.reviews),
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
