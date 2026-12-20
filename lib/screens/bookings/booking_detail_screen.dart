import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../utils/formatters.dart';
import '../payment/payment_screen.dart';
import 'eticket_screen.dart';
import '../ulasan/ulasan_wisata_page.dart';

class BookingDetailScreen extends StatefulWidget {
  final BookingModel booking;
  const BookingDetailScreen({super.key, required this.booking});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late BookingModel _booking;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  Future<void> _refresh() async {
    final fresh = await context.read<BookingProvider>().fetchBookingDetail(
      _booking.id,
    );
    if (mounted) {
      setState(() => _booking = fresh);
    }
  }

  Future<void> _confirmCancel() async {
    if (!_booking.canBeCancelled) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pemesanan PENDING?'),
        content: const Text(
          'Status pemesanan akan diubah menjadi CANCELLED tanpa mengubah kuota jadwal dan tanpa proses refund.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final updated = await context.read<BookingProvider>().cancelBooking(
        _booking.id,
      );
      if (!mounted) return;
      setState(() => _booking = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pemesanan dibatalkan. Kuota tidak berubah.'),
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

  Future<void> _downloadPdf() async {
    setState(() => _downloading = true);
    try {
      await context.read<BookingProvider>().downloadAndOpenETicketPdf(_booking);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.watch<BookingProvider>().submitting;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pemesanan')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _booking.bookingCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Chip(label: Text(_booking.status)),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      _booking.bookable?.name ?? '-',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Jenis Layanan: ${_booking.isTour ? "Paket Tur Wisata" : "Tiket Destinasi Harian"}',
                    ),
                    Text('Jadwal: ${_booking.schedule?.label ?? "-"}'),
                    Text(
                      'Jumlah: ${_booking.quantity} ${_booking.isTour ? "peserta" : "tiket"}',
                    ),
                    if (_booking.hasDiscount) ...[
                      Text(
                        'Subtotal: ${AppFormatters.rupiah(_booking.subtotalPrice)}',
                      ),
                      Text(
                        'Potongan Kupon (${_booking.coupon?.code ?? "-"}): -${AppFormatters.rupiah(_booking.discountAmount)}',
                      ),
                    ],
                    Text(
                      'Total Tagihan: ${AppFormatters.rupiah(_booking.totalPrice)}',
                    ),
                    if (_booking.payment != null) ...[
                      const Divider(height: 20),
                      Text(
                        'Metode Pembayaran: ${_booking.payment!.paymentMethod}',
                      ),
                      Text('Status Pembayaran: ${_booking.payment!.status}'),
                      if (_booking.payment!.paidAt != null)
                        Text(
                          'Waktu Lunas: ${AppFormatters.formatDateTime(_booking.payment!.paidAt)}',
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            
            if (_booking.bookableType == 'destination') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ulasan Wisata',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lihat kelayakan, kelola ulasan, percakapan, '
                        'dan histori pengalaman wisata Anda.',
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    UlasanWisataPage(idPemesanan: _booking.id),
                              ),
                            );
                          },
                          icon: const Icon(Icons.rate_review_outlined),
                          label: const Text('Kelola Ulasan Wisata'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],

            if (_booking.isPending) ...[
              FilledButton.icon(
                onPressed: submitting
                    ? null
                    : () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentScreen(booking: _booking),
                          ),
                        );
                        if (mounted) await _refresh();
                      },
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Lanjutkan Simulasi Pembayaran'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
            ],
            // Aturan bisnis FK-05: Tombol Batal HANYA aktif & tampil jika status == PENDING
            if (_booking.canBeCancelled)
              OutlinedButton.icon(
                onPressed: submitting ? null : _confirmCancel,
                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                label: const Text(
                  'Batalkan Pesanan (PENDING)',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            if (_booking.isPaid) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ETicketScreen(booking: _booking),
                    ),
                  );
                },
                icon: const Icon(Icons.qr_code_2_rounded),
                label: const Text('Buka Dokumen E-Ticket Digital'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _downloading ? null : _downloadPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(
                  _downloading ? 'Mengunduh PDF...' : 'Unduh E-Ticket PDF',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
