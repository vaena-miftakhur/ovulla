import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/model/waktu_pencegahan_models.dart';

class WaktuPencegahanCard extends StatefulWidget {
  final WaktuPencegahanSchedule schedule;
  final ContraceptionSettings contraceptionSettings;
  final VoidCallback onTap;
  final VoidCallback? onMarkDone;

  const WaktuPencegahanCard({
    super.key,
    required this.schedule,
    required this.contraceptionSettings,
    required this.onTap,
    this.onMarkDone,
  });

  @override
  State<WaktuPencegahanCard> createState() => _WaktuPencegahanCardState();
}

class _WaktuPencegahanCardState extends State<WaktuPencegahanCard> {
  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _slateBlue = Color(0xFF3E5879);
  static const Color _mutedGrey = Color(0xFF6B7280);
  static const Color _pinkAccent = Color(0xFFE85D9A);
  static const Color _pinkSoft = Color(0xFFFFEFF6);
  static const Color _softDivider = Color(0xFFE6ECF3);

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agt',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  bool _doneToday = false;

  TextStyle _font(
    double size,
    FontWeight weight, {
    Color color = _navy,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  String _formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  ({String statusText, bool isWarning, List<DateTime> displayDates})
  _resolvePreventionStatus(DateTime today) {
    final rawDates = widget.schedule.highRiskDates;
    if (rawDates.isEmpty) {
      return (
        statusText: 'Periode pencegahan belum tersedia',
        isWarning: false,
        displayDates: const [],
      );
    }

    final firstDate = _normalize(rawDates.first);
    final lastDate = _normalize(rawDates.last);

    if (today.isBefore(firstDate)) {
      final daysLeft = firstDate.difference(today).inDays;
      return (
        statusText: '$daysLeft hari menuju waktu pencegahan',
        isWarning: false,
        displayDates: rawDates,
      );
    }

    if (!today.isAfter(lastDate)) {
      return (
        statusText: 'Peringatan: Hari ini termasuk waktu pencegahan',
        isWarning: true,
        displayDates: rawDates,
      );
    }

    final cycleShift = Duration(days: widget.schedule.cycleLength);
    final nextCycleDates = [
      for (final d in rawDates) _normalize(d.add(cycleShift)),
    ];
    final nextFirst = nextCycleDates.first;
    final nextLast = nextCycleDates.last;

    if (today.isBefore(nextFirst)) {
      final daysLeft = nextFirst.difference(today).inDays;
      return (
        statusText:
            '$daysLeft hari lagi ke prediksi berikutnya · ${_formatShortDate(nextFirst)}',
        isWarning: false,
        displayDates: nextCycleDates,
      );
    }

    if (!today.isAfter(nextLast)) {
      return (
        statusText: 'Peringatan: Hari ini termasuk waktu pencegahan',
        isWarning: true,
        displayDates: nextCycleDates,
      );
    }

    return (
      statusText: 'Menunggu pembaruan siklus berikutnya',
      isWarning: false,
      displayDates: nextCycleDates,
    );
  }

  String _resolveScheduleDateLabel(DateTime today) {
    final settings = widget.contraceptionSettings;
    final scheduledDate = settings.method == ContraceptionMethod.kbSuntik
        ? _normalize(
            settings.lastUsedOrIntercourseDate.add(const Duration(days: 84)),
          )
        : today;

    if (scheduledDate == today) return 'Hari ini';
    return _formatShortDate(scheduledDate);
  }

  void _onSudahkanPressed() {
    setState(() => _doneToday = true);
    widget.onMarkDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final prevention = _resolvePreventionStatus(today);
    final settings = widget.contraceptionSettings;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFD6E2F0), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Waktu Pencegahan',
              style: _font(18, FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 4),

            // Hitung mundur / Peringatan Hari H / Prediksi siklus berikutnya
            Text(
              prevention.statusText,
              style: _font(
                13,
                FontWeight.w700,
                color: prevention.isWarning ? _pinkAccent : _slateBlue,
                height: 1.35,
              ),
            ),

            const SizedBox(height: 14),

            // Buletan tanggal bersilang
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < prevention.displayDates.length; i++) ...[
                    _CrossedDateBubble(
                      day: prevention.displayDates[i].day,
                      monthLabel: _months[prevention.displayDates[i].month - 1],
                    ),
                    if (i != prevention.displayDates.length - 1)
                      const SizedBox(width: 5),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Pesan deskripsi abu
            Text(
              'Tunda berhubungan atau gunakan pengaman',
              style: _font(
                12.5,
                FontWeight.w500,
                color: _mutedGrey,
                height: 1.4,
              ),
            ),

            // Bagian jadwal kontrasepsi tanpa card pembungkus, dipisah garis abu samar
            if (settings.isConfigured) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, thickness: 1, color: _softDivider),
              ),
              Text(
                'Jadwal kontrasepsi',
                style: _font(12, FontWeight.w600, color: _mutedGrey),
              ),
              const SizedBox(height: 6),

              // Kiri: Hari + Jam & Jenis kontrasepsi | Kanan: Tombol Sudah sejajar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: _resolveScheduleDateLabel(today),
                                style: _font(15, FontWeight.w800, color: _navy),
                              ),
                              TextSpan(
                                text: ' · ${settings.formattedTime}',
                                style: _font(
                                  14.5,
                                  FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          settings.method.label,
                          style: _font(
                            11.5,
                            FontWeight.w500,
                            color: _mutedGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _onSudahkanPressed,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _doneToday ? const Color(0xFFE7F5EE) : _pinkSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _doneToday
                              ? const Color(0xFF157347).withValues(alpha: 0.35)
                              : _pinkAccent.withValues(alpha: 0.40),
                        ),
                      ),
                      child: Text(
                        'Sudah',
                        style: _font(
                          11.5,
                          FontWeight.w700,
                          color: _doneToday
                              ? const Color(0xFF157347)
                              : _pinkAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CrossedDateBubble extends StatelessWidget {
  final int day;
  final String monthLabel;

  const _CrossedDateBubble({required this.day, required this.monthLabel});

  static const Color _pinkAccent = Color(0xFFE85D9A);
  static const Color _pinkSoft = Color(0xFFFFEFF6);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: _pinkSoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: _pinkAccent.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  color: const Color(0xFF0B1E3B),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                monthLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  color: _pinkAccent,
                ),
              ),
            ],
          ),
          IgnorePointer(
            child: Transform.rotate(
              angle: -0.45,
              child: Container(
                width: 26,
                height: 1.4,
                decoration: BoxDecoration(
                  color: _pinkAccent.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
