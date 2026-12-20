import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pandeglangtrip_mobile/models/jadwal_tiket_model.dart';
import 'package:pandeglangtrip_mobile/providers/jadwal_tiket_provider.dart';

class JadwalTiketFormPage extends StatefulWidget {
  final JadwalTiketProvider provider;
  final DaftarJadwalModel data;
  final JadwalTiketModel? jadwal;

  const JadwalTiketFormPage({
    super.key,
    required this.provider,
    required this.data,
    this.jadwal,
  });

  @override
  State<JadwalTiketFormPage> createState() => _JadwalTiketFormPageState();
}

class _JadwalTiketFormPageState extends State<JadwalTiketFormPage> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const darkGold = Color(0xFF947021);
  static const ivory = Color(0xFFF7F6F0);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  final _formKey = GlobalKey<FormState>();
  final _kuotaController = TextEditingController();

  DateTime? _mulai;
  DateTime? _berakhir;

  TimeOfDay? _jamBuka;
  TimeOfDay? _jamTutup;

  final Set<String> _hariDipilih = {};

  bool _loading = false;

  bool get _isEdit => widget.jadwal != null;

  DateTime get _hariIni => DateTime.parse(widget.data.hariIni);

  @override
  void initState() {
    super.initState();

    final jadwal = widget.jadwal;

    if (jadwal != null) {
      _mulai = DateTime.tryParse(jadwal.tanggalMulai ?? '');

      _berakhir = DateTime.tryParse(jadwal.tanggalBerakhir ?? '');

      _jamBuka = _parseJam(jadwal.jamBuka);
      _jamTutup = _parseJam(jadwal.jamTutup);

      _hariDipilih.add(jadwal.hariOperasional);

      _kuotaController.text = '${jadwal.kuotaTiket}';
    }
  }

  @override
  void dispose() {
    _kuotaController.dispose();
    super.dispose();
  }

  TimeOfDay _parseJam(String value) {
    final parts = value.split(':');

    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatJam(TimeOfDay? jam) {
    if (jam == null) return 'Pilih jam';

    return '${jam.hour.toString().padLeft(2, '0')}:'
        '${jam.minute.toString().padLeft(2, '0')}';
  }

  String _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return 'Pilih tanggal';

    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/'
        '${tanggal.year}';
  }

  String _tanggalApi(DateTime tanggal) {
    return '${tanggal.year}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.day.toString().padLeft(2, '0')}';
  }

  int get _durasi {
    if (_mulai == null || _berakhir == null) {
      return 0;
    }

    return DateTime.utc(_berakhir!.year, _berakhir!.month, _berakhir!.day)
            .difference(DateTime.utc(_mulai!.year, _mulai!.month, _mulai!.day))
            .inDays +
        1;
  }

  bool get _periodeValid =>
      _mulai != null &&
      _berakhir != null &&
      !_mulai!.isBefore(_hariIni) &&
      _durasi >= 1 &&
      _durasi <= 7;

  Map<String, DateTime> get _hariDalamPeriode {
    final hasil = <String, DateTime>{};

    if (!_periodeValid) return hasil;

    for (int i = 0; i < _durasi; i++) {
      final tanggal = DateTime(_mulai!.year, _mulai!.month, _mulai!.day + i);

      hasil[widget.data.hariOperasional[tanggal.weekday - 1]] = tanggal;
    }

    return hasil;
  }

  int get _kuota => int.tryParse(_kuotaController.text.trim()) ?? 0;

  int get _totalKapasitas => _hariDipilih.length * _kuota;

  void _pesan(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: forest));
  }

  Future<void> _pilihTanggal(bool tanggalMulai) async {
    if (!tanggalMulai && _mulai == null) {
      _pesan('Pilih tanggal mulai terlebih dahulu.');
      return;
    }

    if (!tanggalMulai && _mulai!.isBefore(_hariIni)) {
      _pesan('Tanggal mulai tidak boleh sebelum hari ini.');
      return;
    }

    final firstDate = tanggalMulai ? _hariIni : _mulai!;

    final lastDate = tanggalMulai
        ? DateTime(_hariIni.year + 20, 12, 31)
        : DateTime(_mulai!.year, _mulai!.month, _mulai!.day + 6);

    var initialDate = tanggalMulai
        ? (_mulai ?? firstDate)
        : (_berakhir ?? firstDate);

    if (initialDate.isBefore(firstDate) || initialDate.isAfter(lastDate)) {
      initialDate = firstDate;
    }

    final hasil = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: tanggalMulai ? 'Pilih Tanggal Mulai' : 'Pilih Tanggal Berakhir',
    );

    if (!mounted || hasil == null) return;

    setState(() {
      if (tanggalMulai) {
        _mulai = hasil;

        if (_berakhir != null && (_berakhir!.isBefore(hasil) || _durasi > 7)) {
          _berakhir = null;
        }
      } else {
        _berakhir = hasil;
      }

      _hariDipilih.removeWhere((hari) => !_hariDalamPeriode.containsKey(hari));
    });
  }

  Future<void> _pilihJam(bool buka) async {
    final hasil = await showTimePicker(
      context: context,

      initialTime: buka
          ? (_jamBuka ?? const TimeOfDay(hour: 8, minute: 0))
          : (_jamTutup ?? const TimeOfDay(hour: 17, minute: 0)),

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (!mounted || hasil == null) return;

    setState(() {
      if (buka) {
        _jamBuka = hasil;
      } else {
        _jamTutup = hasil;
      }
    });
  }

  Future<void> _simpan() async {
    if (_loading) return;

    if (!_periodeValid) {
      _pesan('Lengkapi periode jadwal maksimal 7 hari kalender.');
      return;
    }

    if (_hariDipilih.isEmpty) {
      _pesan('Pilih minimal satu hari operasional.');
      return;
    }

    if (_hariDipilih.any((hari) => !_hariDalamPeriode.containsKey(hari))) {
      _pesan('Hari operasional harus berada dalam periode.');
      return;
    }

    if (_jamBuka == null || _jamTutup == null) {
      _pesan('Lengkapi jam operasional.');
      return;
    }

    final menitBuka = _jamBuka!.hour * 60 + _jamBuka!.minute;

    final menitTutup = _jamTutup!.hour * 60 + _jamTutup!.minute;

    if (menitTutup <= menitBuka) {
      _pesan('Jam tutup harus lebih besar dari jam buka.');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final data = <String, dynamic>{
      'tanggal_mulai': _tanggalApi(_mulai!),
      'tanggal_berakhir': _tanggalApi(_berakhir!),

      'hari_operasional': widget.data.hariOperasional
          .where(_hariDipilih.contains)
          .toList(),

      'jam_buka': _formatJam(_jamBuka),
      'jam_tutup': _formatJam(_jamTutup),
      'kuota_tiket': _kuota,
    };

    setState(() {
      _loading = true;
    });

    try {
      final String message;

      if (_isEdit) {
        message = await widget.provider.ubahJadwal(
          idDestinasi: widget.data.destinasi.id,
          idJadwal: widget.jadwal!.idJadwal,
          data: data,
        );
      } else {
        message = await widget.provider.tambahJadwal(
          idDestinasi: widget.data.destinasi.id,
          data: data,
        );
      }

      if (!mounted) return;

      _pesan(message);

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      _pesan(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: gold,

        title: Text(
          _isEdit ? 'Ubah Jadwal' : 'Tambah Jadwal',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),

          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _header(),

                      const SizedBox(height: 18),

                      _section(
                        icon: Icons.date_range_outlined,
                        title: 'Periode Jadwal',
                        children: [
                          const Text(
                            'Tentukan periode maksimal '
                            '7 hari kalender.',
                            style: TextStyle(color: muted),
                          ),

                          const SizedBox(height: 15),

                          _picker(
                            'Tanggal Mulai *',
                            _formatTanggal(_mulai),
                            Icons.calendar_today_outlined,
                            () => _pilihTanggal(true),
                          ),

                          const SizedBox(height: 13),

                          _picker(
                            'Tanggal Berakhir *',
                            _formatTanggal(_berakhir),
                            Icons.calendar_today_outlined,
                            () => _pilihTanggal(false),
                          ),

                          const SizedBox(height: 12),

                          _info(
                            'Jadwal tidak diperpanjang '
                            'secara otomatis.',
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _section(
                        icon: Icons.calendar_month_outlined,
                        title: 'Hari Operasional',
                        children: [
                          Text(
                            _isEdit
                                ? 'Pilih satu hari operasional.'
                                : 'Pilih satu atau beberapa hari '
                                      'dalam periode tanggal.',

                            style: const TextStyle(color: muted),
                          ),

                          const SizedBox(height: 15),

                          _buildPilihanHari(),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _section(
                        icon: Icons.access_time,
                        title: 'Jam Operasional',
                        children: [
                          _picker(
                            'Jam Buka *',
                            _formatJam(_jamBuka),
                            Icons.access_time,
                            () => _pilihJam(true),
                          ),

                          const SizedBox(height: 13),

                          _picker(
                            'Jam Tutup *',
                            _formatJam(_jamTutup),
                            Icons.access_time,
                            () => _pilihJam(false),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            'Waktu menggunakan WIB.',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _section(
                        icon: Icons.confirmation_number_outlined,
                        title: 'Kuota Tiket Harian',
                        children: [
                          TextFormField(
                            controller: _kuotaController,

                            enabled: !_loading,

                            keyboardType: TextInputType.number,

                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],

                            decoration: InputDecoration(
                              labelText: 'Kuota Tiket *',
                              hintText: 'Masukkan jumlah tiket',
                              suffixText: 'tiket',
                              filled: true,

                              fillColor: const Color(0xFFF5F8F5),

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),

                            onChanged: (_) => setState(() {}),

                            validator: (value) {
                              final kuota = int.tryParse(value?.trim() ?? '');

                              if (kuota == null || kuota < 1) {
                                return 'Kuota minimal 1 tiket.';
                              }

                              if (kuota > 1000000) {
                                return 'Kuota maksimal 1.000.000 tiket.';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            'Kuota berlaku untuk setiap hari '
                            'operasional yang dipilih.',

                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildRingkasan(),

                      const SizedBox(height: 18),

                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: forest,
                          foregroundColor: gold,
                          padding: const EdgeInsets.all(16),
                        ),

                        onPressed: _loading ? null : _simpan,

                        icon: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),

                        label: Text(
                          _loading
                              ? 'Menyimpan...'
                              : _isEdit
                              ? 'Simpan Perubahan'
                              : 'Simpan Jadwal',
                        ),
                      ),

                      const SizedBox(height: 10),

                      OutlinedButton(
                        onPressed: _loading
                            ? null
                            : () => Navigator.of(context).pop(),

                        child: const Text('Batal'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(23),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        gradient: const LinearGradient(colors: [forest, emerald]),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.edit_calendar_outlined, color: gold, size: 32),

          const SizedBox(height: 12),

          Text(
            _isEdit ? 'Perubahan Jadwal' : 'Jadwal Operasional Baru',

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            widget.data.destinasi.name,

            style: const TextStyle(color: gold, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: const Color(0xFFE0E8E1)),

        boxShadow: const [
          BoxShadow(
            color: Color(0x10103C32),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),

                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(10),
                ),

                child: Icon(icon, color: emerald),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    color: forest,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 28, color: Color(0xFFE1D4AF)),

          ...children,
        ],
      ),
    );
  }

  Widget _picker(
    String label,
    String value,
    IconData icon,
    VoidCallback action,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(
          label,
          style: const TextStyle(
            color: forest,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 7),

        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _loading ? null : action,

          child: Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: const Color(0xFFF5F8F5),

              borderRadius: BorderRadius.circular(12),

              border: Border.all(color: const Color(0xFFDCE5DD)),
            ),

            child: Row(
              children: [
                Expanded(child: Text(value)),

                Icon(icon, color: emerald, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPilihanHari() {
    final hariTersedia = _hariDalamPeriode;

    return Wrap(
      spacing: 8,
      runSpacing: 10,

      children: widget.data.hariOperasional.map((hari) {
        final tersedia = hariTersedia.containsKey(hari);

        final dipilih = _hariDipilih.contains(hari);

        return FilterChip(
          label: Text(hari),
          selected: dipilih,
          selectedColor: sage,
          checkmarkColor: emerald,

          avatar: Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: tersedia ? emerald : muted,
          ),

          onSelected: !tersedia || _loading
              ? null
              : (value) {
                  setState(() {
                    if (value) {
                      if (_isEdit) {
                        _hariDipilih.clear();
                      }

                      _hariDipilih.add(hari);
                    } else {
                      _hariDipilih.remove(hari);
                    }
                  });
                },
        );
      }).toList(),
    );
  }

  Widget _info(String text) {
    return Container(
      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E4),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline, color: darkGold, size: 18),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              text,

              style: const TextStyle(color: darkGold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasan() {
    return _section(
      icon: Icons.summarize_outlined,
      title: 'Ringkasan Jadwal',

      children: [
        _ringkasanItem(
          'Periode',
          _periodeValid
              ? '${_formatTanggal(_mulai)} - '
                    '${_formatTanggal(_berakhir)}'
              : 'Belum valid',
        ),

        _ringkasanItem('Hari dipilih', '${_hariDipilih.length} hari'),

        _ringkasanItem(
          'Hari operasional',
          _hariDipilih.isEmpty
              ? 'Belum dipilih'
              : widget.data.hariOperasional
                    .where(_hariDipilih.contains)
                    .join(', '),
        ),

        _ringkasanItem(
          'Jam operasional',
          _jamBuka == null || _jamTutup == null
              ? '—'
              : '${_formatJam(_jamBuka)} - '
                    '${_formatJam(_jamTutup)} WIB',
        ),

        _ringkasanItem('Kuota tiket/hari', '$_kuota tiket'),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: sage,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Total Kapasitas Jadwal',
                style: TextStyle(color: forest, fontSize: 12),
              ),

              const SizedBox(height: 8),

              Text(
                '$_totalKapasitas tiket',

                style: const TextStyle(
                  color: emerald,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ringkasanItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,

              style: const TextStyle(
                color: forest,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
