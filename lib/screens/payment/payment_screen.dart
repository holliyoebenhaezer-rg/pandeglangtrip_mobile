import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/api_config.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../bookings/eticket_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;
  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late String _selectedMethod;

  String? get _requiredMethod => widget.booking.coupon?.paymentMethod;

  @override
  void initState() {
    super.initState();
    _selectedMethod = _requiredMethod ?? ApiConfig.paymentMethods.first;
  }

  String _methodLabel(String method) {
    switch (method) {
      case 'QRIS':
        return 'QRIS';
      case 'DANA':
        return 'Dompet Digital DANA';
      case 'OVO':
        return 'Dompet Digital OVO';
      case 'GOPAY':
        return 'Dompet Digital GoPay';
      case 'TRANSFER_BANK':
        return 'Transfer Bank Virtual Account';
      default:
        return method;
    }
  }

  String _methodSubtitle(String method) {
    switch (method) {
      case 'QRIS':
        return 'Scan QR dari e-wallet atau mobile banking';
      case 'DANA':
        return 'Bayar instan via DANA';
      case 'OVO':
        return 'Bayar instan via OVO';
      case 'GOPAY':
        return 'Bayar instan via GoPay';
      case 'TRANSFER_BANK':
        return 'Transfer via Virtual Account bank';
      default:
        return method;
    }
  }

  Future<void> _confirm() async {
    final provider = context.read<BookingProvider>();
    try {
      final paidBooking = await provider.confirmPayment(
        bookingId: widget.booking.id,
        paymentMethod: _selectedMethod,
      );
      if (!mounted) return;
      await context.read<CouponProvider>().fetchMyCoupon();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.accent,
          content: Text('Pembayaran berhasil! E-Ticket Anda sudah siap.'),
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ETicketScreen(booking: paidBooking),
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
    final b = widget.booking;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.bookingCode,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.bookable?.name ?? '-',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jadwal: ${b.schedule?.label ?? "-"}',
                      style: const TextStyle(color: AppColors.secondaryText),
                    ),
                    Text(
                      'Jumlah: ${b.quantity} ${b.isTour ? "peserta" : "tiket"}',
                      style: const TextStyle(color: AppColors.secondaryText),
                    ),
                    const Divider(height: 22),
                    if (b.hasDiscount) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(AppFormatters.rupiah(b.subtotalPrice)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Potongan Kupon (${b.coupon?.code ?? "-"})',
                            style: const TextStyle(color: AppColors.accent),
                          ),
                          Text(
                            '-${AppFormatters.rupiah(b.discountAmount)}',
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pembayaran'),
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
            ),
            if (_requiredMethod != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent.withAlpha(70)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 18, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kupon ${b.coupon?.code ?? ""} berlaku untuk pembayaran via ${_requiredMethod!.replaceAll('_', ' ')}.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Pilih Kanal Pembayaran:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _selectedMethod,
              onChanged: (val) {
                if (val != null && (_requiredMethod == null || _requiredMethod == val)) {
                  setState(() => _selectedMethod = val);
                }
              },
              child: Column(
                children: ApiConfig.paymentMethods.map((method) {
                  final bool allowed = _requiredMethod == null || _requiredMethod == method;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Opacity(
                      opacity: allowed ? 1.0 : 0.45,
                      child: Card(
                        child: RadioListTile<String>(
                          value: method,
                          enabled: allowed,
                          activeColor: AppColors.accent,
                          title: Text(
                            _methodLabel(method),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(_methodSubtitle(method)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: submitting ? null : _confirm,
              icon: const Icon(Icons.verified_outlined),
              label: Text(
                submitting
                    ? 'Memproses Pembayaran...'
                    : 'Konfirmasi Pembayaran',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
