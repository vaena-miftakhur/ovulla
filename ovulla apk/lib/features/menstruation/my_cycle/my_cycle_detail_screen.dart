import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/menstruation/my_cycle/cycle_item_breakdown_screen.dart';
import 'package:ovulla/features/menstruation/my_cycle/my_cycle_home_section.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';
import 'package:ovulla/features/shared_features/calendar/screens/calendar_screen.dart';

class CycleHistoryItemCard extends StatelessWidget {
  final CycleSummaryRecord item;
  final VoidCallback? onTap;
  final bool showDividerBelow;
  final bool usePinkCardStyle;

  const CycleHistoryItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.showDividerBelow = false,
    this.usePinkCardStyle = false,
  });

  static const Color _pink = Color(0xFFFD36AB);
  static const Color _textBlack = Color(0xFF111111);
  static const Color _textGrey = Color(0xFF6B7280);
  static const Color _ultraSoftDivider = Color(0xFFF1F4F9);
  static const Color _mensPink = Color(0xFFFF3B8D);
  static const Color _follicularSoftBlue = Color(0xFFDCE7FF);
  static const Color _ovulationPink = Color(0xFFFF85B8);
  static const Color _lutealSoftBlue = Color(0xFFEEF2FC);

  static String formatDayMonth(DateTime d) {
    final String day = d.day.toString().padLeft(2, '0');
    final String month = MyCycleDataHelper.shortMonthsId[d.month - 1];
    return '$day $month';
  }

  String _formatDateLabel(CycleSummaryRecord record) {
    if (record.isCurrent) {
      return 'Dimulai ${formatDayMonth(record.startDate)}';
    }

    final DateTime start = record.startDate;
    final DateTime end = record.endDate;
    final int currentYear = DateTime.now().year;
    final bool hasDifferentYear =
        start.year != end.year ||
        start.year != currentYear ||
        end.year != currentYear;

    if (!hasDifferentYear) {
      return '${formatDayMonth(start)} - ${formatDayMonth(end)}';
    }

    if (start.year == end.year) {
      return '${formatDayMonth(start)} - ${formatDayMonth(end)} ${end.year}';
    }

    return '${formatDayMonth(start)} ${start.year} - ${formatDayMonth(end)} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    final String topTitle = item.isCurrent
        ? 'Siklus haid saat ini : ${item.cycleDurationDays} hari'
        : 'Siklus sebelumnya : ${item.cycleDurationDays} hari';

    final VoidCallback defaultTap = () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CycleItemBreakdownScreen(cycle: item),
        ),
      );
    };

    if (usePinkCardStyle) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: _pink,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap ?? defaultTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDateLabel(item),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _PhaseBar(item: item, onPinkCard: true),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap ?? defaultTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topTitle,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: _textBlack,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _formatDateLabel(item),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: _textGrey,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _PhaseBar(item: item),
              ],
            ),
          ),
        ),
        if (showDividerBelow)
          const Divider(height: 1, thickness: 0.8, color: _ultraSoftDivider),
      ],
    );
  }
}

class _PhaseBar extends StatelessWidget {
  final CycleSummaryRecord item;
  final bool onPinkCard;

  const _PhaseBar({required this.item, this.onPinkCard = false});

  @override
  Widget build(BuildContext context) {
    final Color mensColor = onPinkCard
        ? const Color(0xFF011837)
        : CycleHistoryItemCard._mensPink;
    final Color follicularColor = onPinkCard
        ? const Color(0xFFFFD6E7)
        : CycleHistoryItemCard._follicularSoftBlue;
    final Color ovColor = onPinkCard
        ? Colors.white
        : CycleHistoryItemCard._ovulationPink;
    final Color lutealColor = onPinkCard
        ? const Color(0xFF1E3A66)
        : CycleHistoryItemCard._lutealSoftBlue;

    return Row(
      children: [
        Expanded(
          flex: math.max(1, item.periodDurationDays),
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: mensColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 9,
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: follicularColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 1,
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: ovColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: math.max(
            2,
            item.cycleDurationDays - (item.periodDurationDays + 10),
          ),
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: lutealColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }
}

// TEMPEL di my_cycle_detail_screen.dart:
// ganti semua kode mulai dari `enum _CyclePhaseKey` sampai akhir file.

enum _CyclePhaseKey { menstruation, follicular, ovulation, luteal }

const Color _ink = Color(0xFF2B1B66);
const Color _muted = Color(0xFF6F639C);
const Color _violet = Color(0xFF7C5CFC);
const Color _rose = Color(0xFFE0317D);

TextStyle _font(double size, FontWeight weight, [Color color = _ink]) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.25,
    );

class _Phase {
  final _CyclePhaseKey key;
  final String name;
  final String desc;
  final String summary;
  final List<String> tips;
  final List<Color> colors;
  final int firstDay;
  final int lastDay;

  const _Phase({
    required this.key,
    required this.name,
    required this.desc,
    required this.summary,
    required this.tips,
    required this.colors,
    required this.firstDay,
    required this.lastDay,
  });
}

class MyCycleDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? questionnaireData;

  const MyCycleDetailScreen({super.key, this.questionnaireData});

  @override
  State<MyCycleDetailScreen> createState() => _MyCycleDetailScreenState();
}

class _MyCycleDetailScreenState extends State<MyCycleDetailScreen> {
  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  // Posisi tiap titik pada lebar desain 390.
  static const List<Offset> _nodes = [
    Offset(110, 50),
    Offset(280, 225),
    Offset(110, 400),
    Offset(280, 575),
    Offset(195, 745),
  ];

  /// Membuka kalender untuk mencatat haid. Halaman ini memantau
  /// CycleDataStore, jadi langsung berubah setelah tanggal disimpan.
  void _openCalendar(Map<String, dynamic>? data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            foregroundColor: _ink,
          ),
          body: CalendarScreen(questionnaireData: data),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Data yang sama dengan cycle header, kalender, dan kuesioner
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: CycleDataStore.data,
      builder: (context, stored, _) =>
          _buildPage(context, stored ?? widget.questionnaireData),
    );
  }

  Widget _buildEmpty(Map<String, dynamic>? data) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _ink,
        title: Text('Siklus Haid Saya', style: _font(19, FontWeight.w800)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Belum ada catatan haid. Catat hari pertama haidmu untuk mulai.',
                textAlign: TextAlign.center,
                style: _font(15, FontWeight.w700, _muted),
              ),
              const SizedBox(height: 16),
              _LogButton(onPressed: () => _openCalendar(data)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, Map<String, dynamic>? data) {
    final record = MenstrualCycleRecord.fromQuestionnaire(data);
    if (data == null || !record.hasLoggedPeriod) return _buildEmpty(data);

    final today = MyCycleDataHelper.normalizeDate(DateTime.now());
    final DateTime cycleStart = record.lastPeriodDate;
    final int length = record.cycleLength;
    final int period = record.periodDuration.clamp(1, math.min(14, length - 3));
    // Aturan yang sama dengan kalender dan cycle header
    final int ovDay = (length - 14).clamp(10, length - 2);

    final int day = math.max(0, today.difference(cycleStart).inDays) + 1;
    DateTime dateOf(int d) =>
        DateTime(cycleStart.year, cycleStart.month, cycleStart.day + d - 1);

    // Telat: sudah masuk tanggal perkiraan haid tetapi belum dicatat
    final DateTime expected = dateOf(length + 1);
    final bool isLate = !today.isBefore(expected);
    final int lateDays = today.difference(expected).inDays;

    String short(DateTime d) =>
        '${d.day} ${MyCycleDataHelper.shortMonthsId[d.month - 1]}';
    String range(int a, int b) {
      final s = dateOf(a), e = dateOf(b);
      if (a >= b) return short(s);
      return s.month == e.month
          ? '${s.day}–${short(e)}'
          : '${short(s)} – ${short(e)}';
    }

    final bool fertile =
        !isLate && day > period && day >= ovDay - 4 && day <= ovDay + 1;
    final int toNext = length - day + 1;

    final phases = [
      _Phase(
        key: _CyclePhaseKey.menstruation,
        name: 'Haid',
        desc: 'Rahim meluruhkan lapisannya',
        summary:
            'Lapisan dinding rahim meluruh dan keluar sebagai darah haid. Hari pertama haid dihitung sebagai hari ke-1 siklus.',
        tips: const [
          'Kompres hangat di perut bawah bila kram',
          'Cukupi asupan zat besi dan cairan',
          'Istirahat cukup dan kurangi beban berlebih',
        ],
        colors: const [Color(0xFFFFD0E2), Color(0xFFFF8FBA)],
        firstDay: 1,
        lastDay: period,
      ),
      _Phase(
        key: _CyclePhaseKey.follicular,
        name: 'Folikuler',
        desc: 'Sel telur sedang matang',
        summary:
            'Sel telur sedang matang, estrogen naik, dan dinding rahim menebal menjelang ovulasi.',
        tips: const [
          'Olahraga sesuai tenaga',
          'Perhatikan perubahan keputihan',
          'Tidur cukup dan teratur',
        ],
        colors: const [Color(0xFFD3E4FF), Color(0xFF82AAFF)],
        firstDay: period + 1,
        lastDay: ovDay - 1,
      ),
      _Phase(
        key: _CyclePhaseKey.ovulation,
        name: 'Ovulasi',
        desc: 'Sel telur dilepaskan',
        summary:
            'Sel telur dilepaskan dari ovarium. Ini puncak masa subur dalam satu siklus.',
        tips: const [
          'Catat suhu basal atau tes ovulasi bila perlu',
          'Jaga hidrasi dan pola makan seimbang',
          'Kelola stres agar hormon tetap stabil',
        ],
        colors: const [Color(0xFFFFF0BC), Color(0xFFFFD24D)],
        firstDay: ovDay,
        lastDay: ovDay,
      ),
      _Phase(
        key: _CyclePhaseKey.luteal,
        name: 'Luteal',
        desc: 'Tubuh bersiap, PMS bisa muncul',
        summary:
            'Tubuh bersiap menyambut siklus berikutnya atau kemungkinan kehamilan setelah masa subur berlalu.',
        tips: const [
          'Kurangi kafein dan garam berlebih bila kembung',
          'Pilih peregangan ringan atau jalan santai',
          'Catat gejala PMS untuk evaluasi siklus depan',
        ],
        colors: const [Color(0xFFE2DAFF), Color(0xFFBBABF5)],
        firstDay: ovDay + 1,
        lastDay: length,
      ),
    ];

    // 4 = titik "haid berikutnya", dipakai saat telat
    final int active = isLate
        ? 4
        : day <= period
        ? 0
        : day < ovDay
            ? 1
            : day == ovDay
                ? 2
                : 3;

    // Isi balon sesuai fase.
    final (String title, String note) = switch (active) {
      4 => ('', ''),
      0 => ('Sedang menstruasi', 'Hari ke-$day menstruasi'),
      1 when day < ovDay - 4 => (
          'Tubuh mulai pulih',
          'Masa subur ${ovDay - 4 - day} hari lagi'
        ),
      1 => ('Persiapan masa subur', 'Ovulasi ${ovDay - day} hari lagi'),
      2 => ('Puncak masa subur', 'Ovulasi hari ini'),
      _ => ('Tubuh bersiap haid', 'Haid berikutnya $toNext hari lagi'),
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chevron_left_rounded,
                            color: _ink),
                      ),
                      const SizedBox(width: 12),
                      Text('Siklus Haid Saya',
                          style: _font(19, FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Hari ini, ${today.day} ${_months[today.month - 1]}',
                    style: _font(13.5, FontWeight.w700, _muted),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Hari $day',
                            style: _font(40, FontWeight.w900)),
                      ),
                      if (fertile)
                        const _Chip(
                          text: 'Masa subur',
                          color: Color(0xFFFFD96A),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 850,
              child: LayoutBuilder(
                builder: (context, box) {
                  final double w = box.maxWidth;
                  final pts = [
                    for (final n in _nodes) Offset(n.dx * w / 390, n.dy),
                  ];
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _FlowPainter(pts, active),
                        ),
                      ),
                      for (int i = 0; i < phases.length; i++) ...[
                        _orb(
                          pts[i],
                          i == active ? 74 : 54,
                          phases[i].colors,
                          _PhaseArt.values[i],
                          ring: i == active,
                          done: i < active,
                          onTap: () => _showPhase(phases[i]),
                        ),
                        if (i == active)
                          _bubble(
                            pts[i],
                            w,
                            '${phases[i].name.toUpperCase()} · '
                            '${range(phases[i].firstDay, phases[i].lastDay)}',
                            title,
                            note,
                            () => _showPhase(phases[i]),
                          )
                        else
                          _label(
                            pts[i],
                            w,
                            phases[i],
                            range(phases[i].firstDay, phases[i].lastDay),
                            i == 2 && day < ovDay
                                ? '${ovDay - day} hari lagi'
                                : null,
                          ),
                      ],
                      _orb(
                        pts[4],
                        isLate ? 74 : 62,
                        const [Color(0xFFFFD6E7), Color(0xFFFF6FA9)],
                        _PhaseArt.nextPeriod,
                        ring: isLate,
                        onTap: isLate ? () => _openCalendar(data) : null,
                      ),
                      if (isLate)
                        // Balon di samping titik, sama seperti fase lain
                        _bubble(
                          pts[4],
                          w,
                          'HAID · ${short(expected).toUpperCase()}',
                          lateDays == 0 ? 'Jadwal haid' : 'Telat $lateDays hari',
                          'Ketuk untuk catat',
                          () => _openCalendar(data),
                        )
                      else
                        Positioned(
                          top: pts[4].dy + 38,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              Text(
                                'Haid berikutnya ${short(expected)}',
                                style: _font(17, FontWeight.w900, _rose),
                              ),
                              Text(
                                '$toNext hari lagi',
                                style: _font(13, FontWeight.w700, _muted),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orb(
    Offset c,
    double size,
    List<Color> colors,
    _PhaseArt art, {
    bool ring = false,
    bool done = false,
    VoidCallback? onTap,
  }) {
    return Positioned(
      left: c.dx - size / 2,
      top: c.dy - size / 2,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.4, -0.5),
                    colors: colors,
                  ),
                  border: ring
                      ? Border.all(color: Colors.white, width: 5)
                      : null,
                  boxShadow: [
                    if (ring)
                      const BoxShadow(
                        color: Color(0x667C5CFC),
                        spreadRadius: 6,
                      ),
                    const BoxShadow(
                      color: Color(0x332B1B66),
                      blurRadius: 14,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                // Gambar yang melambangkan fase
                child: CustomPaint(
                  size: Size.square(size * 0.68),
                  painter: _PhaseArtPainter(art),
                ),
              ),
              // Tanda centang kecil untuk fase yang sudah lewat
              if (done)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _violet,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(Offset c, double w, _Phase p, String dates, String? chip) {
    final bool right = c.dx < w / 2; // teks di kanan titik
    final align = right ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final textAlign = right ? TextAlign.left : TextAlign.right;
    return Positioned(
      left: right ? c.dx + 42 : 12,
      width: right ? w - c.dx - 54 : c.dx - 54,
      top: c.dy - 34,
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(p.name, style: _font(18, FontWeight.w900)),
          Text(dates, style: _font(12.5, FontWeight.w800, _violet)),
          Text(
            p.desc,
            textAlign: textAlign,
            style: _font(13, FontWeight.w600, _muted),
          ),
          if (chip != null) ...[
            const SizedBox(height: 6),
            _Chip(text: chip, color: const Color(0xFFFFEDB3)),
          ],
        ],
      ),
    );
  }

  Widget _bubble(
    Offset c,
    double w,
    String header,
    String title,
    String note,
    VoidCallback onTap,
  ) {
    final bool right = c.dx < w / 2;
    return Positioned(
      left: right ? c.dx + 52 : 12,
      width: right ? w - c.dx - 64 : c.dx - 64,
      top: c.dy - 46,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x267C5CFC),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(header, style: _font(11, FontWeight.w900, _violet)),
              const SizedBox(height: 3),
              Text(title, style: _font(15.5, FontWeight.w900)),
              const SizedBox(height: 2),
              Text(note, style: _font(12.5, FontWeight.w700, _muted)),
            ],
          ),
        ),
      ),
    );
  }

  // Penjelasan dan saran fase, muncul saat titik diketuk.
  void _showPhase(_Phase p) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fase ${p.name.toLowerCase()}',
                  style: _font(20, FontWeight.w900)),
              const SizedBox(height: 8),
              Text(p.summary, style: _font(14, FontWeight.w600, _muted)),
              const SizedBox(height: 16),
              Text('Yang bisa kamu lakukan',
                  style: _font(15, FontWeight.w900)),
              for (final tip in p.tips)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('•  $tip',
                      style: _font(14, FontWeight.w600, _muted)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LogButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _rose,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text('Catat haid', style: _font(13, FontWeight.w800, Colors.white)),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;

  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: _font(12.5, FontWeight.w800)),
    );
  }
}

class _FlowPainter extends CustomPainter {
  final List<Offset> points;
  final int active;

  const _FlowPainter(this.points, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final solid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = _violet;
    final dot = Paint()..color = const Color(0xFFC9BCFB);

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      final double mid = (a.dy + b.dy) / 2;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy);

      // Garis penuh untuk yang sudah lewat, titik-titik untuk yang akan datang.
      if (i < active) {
        canvas.drawPath(path, solid);
      } else {
        for (final metric in path.computeMetrics()) {
          for (double d = 0; d < metric.length; d += 13) {
            canvas.drawCircle(
              metric.getTangentForOffset(d)!.position,
              3,
              dot,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_FlowPainter old) =>
      old.active != active || old.points[0] != points[0];
}

/// Lambang tiap fase. Urutan empat pertama mengikuti urutan fase.
enum _PhaseArt { drop, sprout, flower, leaf, nextPeriod }

/// Digambar pada kanvas acuan 40 x 40.
class _PhaseArtPainter extends CustomPainter {
  final _PhaseArt art;

  const _PhaseArtPainter(this.art);

  static const Color _red = Color(0xFFE5224B);
  static const Color _green = Color(0xFF3DBB6C);
  static const Color _greenDark = Color(0xFF1F8A4C);
  static const Color _orange = Color(0xFFF28C38);
  static const Color _brown = Color(0xFF9A4F1E);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Path _drop(double cx, double top, double r) {
    final cy = top + r * 1.9;
    return Path()
      ..moveTo(cx, top)
      ..cubicTo(cx + r * 0.35, top + r * 0.7, cx + r, cy - r * 0.6, cx + r, cy)
      ..arcToPoint(Offset(cx - r, cy), radius: Radius.circular(r))
      ..cubicTo(cx - r, cy - r * 0.6, cx - r * 0.35, top + r * 0.7, cx, top)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 40);
    switch (art) {
      // Haid: tetesan darah
      case _PhaseArt.drop:
        final drop = _drop(20, 3, 12);
        canvas.drawPath(drop, _line(Colors.white, 4));
        canvas.drawPath(drop, _fill(_red));
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(20, 25.8), radius: 7.5),
          1.9,
          1.1,
          false,
          _line(Colors.white.withValues(alpha: 0.8), 2.6),
        );

      // Folikuler: tunas yang sedang tumbuh
      case _PhaseArt.sprout:
        canvas.drawPath(
          Path()
            ..moveTo(20, 33)
            ..quadraticBezierTo(19, 25, 20, 16),
          _line(_greenDark, 3),
        );
        final left = Path()
          ..moveTo(19.5, 23)
          ..quadraticBezierTo(7, 25, 5, 13)
          ..quadraticBezierTo(17, 11, 19.5, 23)
          ..close();
        final right = Path()
          ..moveTo(20, 17)
          ..quadraticBezierTo(21, 4, 35, 5)
          ..quadraticBezierTo(34, 18, 20, 17)
          ..close();
        for (final leaf in [left, right]) {
          canvas.drawPath(leaf, _line(Colors.white, 2.6));
          canvas.drawPath(leaf, _fill(_green));
        }
        canvas.drawOval(
          const Rect.fromLTWH(9, 31, 22, 7),
          _fill(const Color(0xFF8A5A3B)),
        );

      // Ovulasi: bunga mekar
      case _PhaseArt.flower:
        const center = Offset(20, 20);
        for (var k = 0; k < 6; k++) {
          final p = center + Offset.fromDirection(k * math.pi / 3, 10);
          canvas.drawCircle(p, 8, _fill(const Color(0xFFFF6FB0)));
          canvas.drawCircle(p, 8, _line(Colors.white, 1.6));
        }
        canvas.drawCircle(center, 7.5, _fill(const Color(0xFFFFD23F)));
        canvas.drawCircle(center, 7.5, _line(Colors.white, 2));

      // Luteal: daun gugur
      case _PhaseArt.leaf:
        final leaf = Path()
          ..moveTo(33, 5)
          ..cubicTo(36, 22, 27, 35, 11, 31)
          ..cubicTo(3, 17, 16, 4, 33, 5)
          ..close();
        canvas.drawPath(leaf, _line(Colors.white, 3));
        canvas.drawPath(leaf, _fill(_orange));
        // Tulang daun dan tangkai
        canvas.drawPath(
          Path()
            ..moveTo(5, 37)
            ..quadraticBezierTo(18, 24, 29, 10),
          _line(_brown, 2.2),
        );
        canvas.drawLine(
          const Offset(17, 25),
          const Offset(25, 25),
          _line(_brown, 1.6),
        );
        canvas.drawLine(
          const Offset(21.5, 19.5),
          const Offset(20, 12.5),
          _line(_brown, 1.6),
        );

      // Haid berikutnya: kalender dengan tetesan
      case _PhaseArt.nextPeriod:
        final page = RRect.fromLTRBR(5, 7, 35, 36, const Radius.circular(6));
        canvas.drawRRect(page, _fill(Colors.white));
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            5,
            7,
            35,
            15,
            topLeft: const Radius.circular(6),
            topRight: const Radius.circular(6),
          ),
          _fill(_rose),
        );
        for (final x in [13.0, 27.0]) {
          canvas.drawLine(Offset(x, 4), Offset(x, 10), _line(_ink, 2.8));
        }
        canvas.drawPath(_drop(20, 17, 5.6), _fill(_red));
    }
  }

  @override
  bool shouldRepaint(_PhaseArtPainter old) => old.art != art;
}