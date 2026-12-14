import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

class ETicketScreen extends StatefulWidget {
  final BookingModel booking;
  const ETicketScreen({super.key, required this.booking});

  @override
  State<ETicketScreen> createState() => _ETicketScreenState();
}

class _ETicketScreenState extends State<ETicketScreen> {
  bool _downloading = false;

  Future<void> _downloadPdf() async {
    setState(() => _downloading = true);
    try {
      final path = await context
          .read<BookingProvider>()
          .downloadAndOpenETicketPdf(widget.booking);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accent,
          content: Text('E-Ticket PDF dibuka: $path'),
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
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;

    return Scaffold(
      appBar: AppBar(title: const Text('E-Ticket Digital')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.heroOverlay, AppColors.heroBg],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PANDEGLANGTRIP · E-TICKET DIGITAL',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          b.bookable?.name ?? '-',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'STATUS TIKET: TERBAYAR (PAID)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _TicketRow(label: 'Kode Pemesanan', value: b.bookingCode, bold: true),
                        _TicketRow(
                          label: 'Jenis Layanan',
                          value: b.isTour ? 'Paket Tur Wisata' : 'Tiket Destinasi Harian',
                        ),
                        _TicketRow(
                          label: 'Lokasi',
                          value: b.bookable?.location ?? 'Kabupaten Pandeglang, Banten',
                        ),
                        _TicketRow(label: 'Nama Wisatawan', value: b.userName ?? '-'),
                        _TicketRow(label: 'Jadwal', value: b.schedule?.label ?? '-'),
                        _TicketRow(
                          label: 'Jumlah Peserta',
                          value: '${b.quantity} orang',
                        ),
                        _TicketRow(
                          label: 'Metode Bayar',
                          value: '${b.payment?.paymentMethod ?? "-"} (Simulasi Internal)',
                        ),
                        _TicketRow(
                          label: 'Waktu Lunas',
                          value: AppFormatters.formatDateTime(b.payment?.paidAt),
                        ),
                        if (b.hasDiscount) ...[
                          _TicketRow(
                            label: 'Subtotal',
                            value: AppFormatters.rupiah(b.subtotalPrice),
                          ),
                          _TicketRow(
                            label: 'Diskon (${b.coupon?.code ?? "Deals"})',
                            value: '-${AppFormatters.rupiah(b.discountAmount)}',
                          ),
                        ],
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Dibayar',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              AppFormatters.rupiah(b.totalPrice),
                              style: const TextStyle(
                                fontSize: 20,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _downloading ? null : _downloadPdf,
              icon: const Icon(Icons.download_rounded),
              label: Text(
                _downloading ? 'Mengunduh E-Ticket PDF...' : 'Unduh & Buka E-Ticket PDF',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tunjukkan dokumen E-Ticket ini saat check-in di lokasi wisata Kabupaten Pandeglang.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _TicketRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
