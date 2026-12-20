import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/destination_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/coupon_checkout_card.dart';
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
    _future = context.read<CatalogProvider>().fetchDestinationDetail(
      widget.destinationId,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CouponProvider>().fetchMyCoupon();
    });
  }

  Future<void> _submitBooking(
    DestinationModel dest,
    int? appliedCouponId,
  ) async {
    if (_selectedScheduleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal jadwal kunjungan terlebih dahulu.'),
        ),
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
        MaterialPageRoute(builder: (_) => PaymentScreen(booking: booking)),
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
                child: Text(
                  snapshot.error?.toString() ?? 'Gagal memuat detail.',
                ),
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
          final claimedCoupon = context
              .watch<CouponProvider>()
              .activeClaimedCoupon;
          final couponEligible =
              claimedCoupon != null &&
              claimedCoupon
                  .checkEligibility(
                    productType: 'destination',
                    subtotal: subtotal,
                  )
                  .eligible;
          final bool applyCoupon = _useCoupon && couponEligible;
          final double discountAmount = applyCoupon
              ? claimedCoupon.calculateDiscount(subtotal)
              : 0.0;
          final double finalTotal = (subtotal - discountAmount).clamp(
            0.0,
            double.infinity,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dest.imageUrl != null && dest.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        dest.imageUrl!,
                        fit: BoxFit.cover,
                        headers: const {'ngrok-skip-browser-warning': 'true'},
                        errorBuilder: (_, _, _) => Container(
                          color: Colors.blueGrey.shade100,
                          child: const Icon(Icons.landscape_rounded, size: 48),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Chip(label: Text(dest.category)),
                    const Spacer(),
                    Text(
                      AppFormatters.rupiah(dest.price),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  dest.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${dest.location}${dest.ownerBusiness != null ? " · ${dest.ownerBusiness}" : ""}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(dest.description),
                if (dest.features != null && dest.features!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Fasilitas / Fitur:',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(dest.features!),
                ],
                const Divider(height: 28),
                Text(
                  'Pilih Jadwal Kunjungan (destination_ticket_schedules)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (schedules.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text('Belum ada jadwal tersedia saat ini.'),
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
                        return RadioListTile<int>(
                          value: sch.id,
                          title: Text(
                            '${AppFormatters.formatDate(sch.visitDate)} (${sch.label})',
                          ),
                          subtitle: Text(
                            'Sisa kuota: ${sch.remainingQuota} dari ${sch.quota}',
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Jumlah Tiket:',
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
                    productType: 'destination',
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
                              dest,
                              applyCoupon ? claimedCoupon.id : null,
                            ),
                      icon: const Icon(Icons.confirmation_num_outlined),
                      label: Text(
                        submitting
                            ? 'Membuat Pesanan...'
                            : 'Pesan Tiket (Status Awal PENDING)',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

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

                const SizedBox(height: 12),

                if (dest.reviews.isNotEmpty) ...[
                  const Divider(height: 32),
                  Text(
                    'Ulasan Wisatawan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...dest.reviews.map(
                    (rev) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(child: Text('${rev.rating}')),
                      title: Text(rev.userName),
                      subtitle: Text(rev.comment ?? '-'),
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
