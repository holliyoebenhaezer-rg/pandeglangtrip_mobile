import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/tour_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/coupon_checkout_card.dart';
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
    final theme = Theme.of(context);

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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tour.imageUrl != null && tour.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        tour.imageUrl!,
                        fit: BoxFit.cover,
                        headers: const {'ngrok-skip-browser-warning': 'true'},
                        errorBuilder: (_, _, _) => Container(
                          color: Colors.teal.shade50,
                          child: const Icon(Icons.map_rounded, size: 48),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Chip(label: Text(tour.duration)),
                    const Spacer(),
                    Text(
                      AppFormatters.rupiah(tour.price),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tour.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pemandu: ${tour.guideName}${tour.ownerBusiness != null ? " · ${tour.ownerBusiness}" : ""}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 12),
                Text(tour.description),
                const SizedBox(height: 12),
                Text(
                  'Rencana Perjalanan (Itinerary):',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(tour.itinerary),
                const Divider(height: 28),
                Text(
                  'Pilih Jadwal Keberangkatan (tour_schedules)',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (schedules.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text('Belum ada jadwal tur tersedia.'),
                    ),
                  )
                else ...[
                  RadioGroup<int>(
                    groupValue: _selectedScheduleId,
                    onChanged: (val) {
                      setState(() {
                        _selectedScheduleId = val;
                        _quantity = 1;
                      });
                    },
                    child: Column(
                      children: schedules.map((sch) {
                        final dateRange = sch.endDate != null
                            ? '${AppFormatters.formatDate(sch.startDate)} – ${AppFormatters.formatDate(sch.endDate)}'
                            : AppFormatters.formatDate(sch.startDate);
                        return RadioListTile<int>(
                          value: sch.id,
                          title: Text('$dateRange (${sch.label})'),
                          subtitle: Text('Sisa kuota: ${sch.remainingQuota} dari ${sch.quota}'),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Jumlah Peserta:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      IconButton.outlined(
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$_quantity',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: _quantity < maxQty
                            ? () => setState(() => _quantity++)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CouponCheckoutCard(
                    productType: 'tour',
                    subtotal: subtotal,
                    useCoupon: _useCoupon,
                    onChanged: (val) => setState(() => _useCoupon = val),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal Tagihan:'),
                      Text(AppFormatters.rupiah(subtotal)),
                    ],
                  ),
                  if (discountAmount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Potongan Kupon (${claimedCoupon!.code}):',
                          style: const TextStyle(color: AppColors.accent),
                        ),
                        Text(
                          '-${AppFormatters.rupiah(discountAmount)}',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Tagihan Akhir:',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        AppFormatters.rupiah(finalTotal),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: submitting
                          ? null
                          : () => _submitBooking(
                                tour,
                                applyCoupon ? claimedCoupon.id : null,
                              ),
                      icon: const Icon(Icons.hiking_outlined),
                      label: Text(
                        submitting
                            ? 'Membuat Pesanan...'
                            : 'Pesan Paket Tur (Status Awal PENDING)',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
