import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/brand_widgets.dart';
import 'booking_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color _statusBg(String status) {
    switch (status) {
      case 'PAID':
        return AppColors.accent;
      case 'CANCELLED':
        return Colors.red.shade700;
      default:
        return AppColors.focusGold;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'PAID':
        return 'Dibayar';
      case 'CANCELLED':
        return 'Dibatalkan';
      default:
        return 'Menunggu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BookingProvider>();
    final filters = <String?, String>{
      null: 'Semua',
      'PENDING': 'Menunggu',
      'PAID': 'Dibayar',
      'CANCELLED': 'Dibatalkan',
    };

    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EyebrowLabel('RIWAYAT TRANSAKSI'),
                SizedBox(height: 4),
                Text(
                  'Pesanan Saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: filters.entries.map((entry) {
                final selected = prov.statusFilter == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    onSelected: (_) => prov.fetchBookings(status: entry.key),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => prov.fetchBookings(status: prov.statusFilter),
              child: prov.loadingList
                  ? const Center(child: CircularProgressIndicator())
                  : prov.bookings.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 90),
                            Icon(Icons.receipt_long_outlined, size: 54, color: AppColors.muted),
                            SizedBox(height: 12),
                            Center(
                              child: Text(
                                'Belum ada riwayat pemesanan.',
                                style: TextStyle(color: AppColors.secondaryText),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: prov.bookings.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final b = prov.bookings[idx];
                            return _HistoryCard(
                              booking: b,
                              statusLabel: _statusLabel(b.status),
                              statusColor: _statusBg(b.status),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final BookingModel booking;
  final String statusLabel;
  final Color statusColor;

  const _HistoryCard({
    required this.booking,
    required this.statusLabel,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BookingDetailScreen(booking: booking),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      booking.bookingCode,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking.bookable?.name ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${booking.isTour ? "Paket wisata" : "Tiket destinasi"} · ${booking.schedule?.label ?? "-"}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.secondaryText,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${booking.quantity} ${booking.isTour ? "peserta" : "tiket"}',
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                  Text(
                    AppFormatters.rupiah(booking.totalPrice),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
