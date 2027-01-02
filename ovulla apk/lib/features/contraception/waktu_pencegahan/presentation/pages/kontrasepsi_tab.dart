import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/model/waktu_pencegahan_models.dart';

class WaktuPencegahanKontrasepsiTab extends StatelessWidget {
  final ContraceptionMethod selectedMethod;
  final DateTime lastDate;
  final TimeOfDay reminderTime;
  final List<ContraceptionHistoryItem> history;
  final ValueChanged<ContraceptionMethod> onMethodSelected;
  final VoidCallback onPickLastDate;
  final VoidCallback onPickReminderTime;
  final VoidCallback onSave;
  final ValueChanged<int> onToggleHistoryStatus;
  final String Function(DateTime) formatFullDate;
  final String Function(TimeOfDay) formatClock;

  const WaktuPencegahanKontrasepsiTab({
    super.key,
    required this.selectedMethod,
    required this.lastDate,
    required this.reminderTime,
    required this.history,
    required this.onMethodSelected,
    required this.onPickLastDate,
    required this.onPickReminderTime,
    required this.onSave,
    required this.onToggleHistoryStatus,
    required this.formatFullDate,
    required this.formatClock,
  });

  static const Color _navy = Color(0xFF011837);
  static const Color _slateText = Color(0xFF475B77);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _pinkAccent = Color(0xFFE85D9A);

  TextStyle _font(
    double size,
    FontWeight weight, {
    Color color = _navy,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        // 1. Katalog jenis-jenis kontrasepsi (tanpa aksi pilih)
        _ContraceptionShelfCard(fontBuilder: _font),
        const SizedBox(height: 16),

        // 2. Card Atur Pengingat + inputan jenis kontrasepsi
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2E9F2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Atur Pengingat',
                style: _font(15.5, FontWeight.w800, color: _navy),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih jenis kontrasepsi, tanggal terakhir, serta jam pengingat.',
                style: _font(
                  12,
                  FontWeight.w500,
                  color: _slateText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),

              // Inputan jenis kontrasepsi yang digunakan
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD6E2F0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.medication_rounded,
                      size: 18,
                      color: _pink,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Jenis kontrasepsi',
                      style: _font(12.5, FontWeight.w600, color: _slateText),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ContraceptionMethod>(
                          value: selectedMethod,
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerEnd,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: _navy,
                          ),
                          style: _font(13, FontWeight.w800, color: _navy),
                          onChanged: (value) {
                            if (value != null) onMethodSelected(value);
                          },
                          items: [
                            for (final method in ContraceptionMethod.values)
                              DropdownMenuItem<ContraceptionMethod>(
                                value: method,
                                child: Text(
                                  method.label,
                                  textAlign: TextAlign.end,
                                  style: _font(
                                    13,
                                    FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              InkWell(
                onTap: onPickLastDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8FC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD6E2F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: _pinkAccent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Terakhir minum / pakai / berhubungan',
                          style: _font(
                            12.5,
                            FontWeight.w600,
                            color: _slateText,
                          ),
                        ),
                      ),
                      Text(
                        formatFullDate(lastDate),
                        style: _font(13, FontWeight.w800, color: _navy),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: onPickReminderTime,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8FC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD6E2F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 18,
                        color: _pinkAccent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Waktu pengingat',
                          style: _font(
                            12.5,
                            FontWeight.w600,
                            color: _slateText,
                          ),
                        ),
                      ),
                      Text(
                        '${formatClock(reminderTime)} WIB',
                        style: _font(13, FontWeight.w800, color: _navy),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Simpan Jadwal & Pengingat',
                    style: _font(14, FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Riwayat
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2E9F2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat Kontrasepsi',
                    style: _font(15.5, FontWeight.w800, color: _navy),
                  ),
                  Text(
                    'Ketuk status untuk ubah',
                    style: _font(11, FontWeight.w600, color: _slateText),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (history.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Belum ada riwayat. Simpan jadwal untuk mulai mencatat status Selesai atau Terlewat.',
                    style: _font(
                      12.5,
                      FontWeight.w500,
                      color: _slateText,
                      height: 1.45,
                    ),
                  ),
                )
              else
                for (var i = 0; i < history.length; i++) ...[
                  _HistoryRow(
                    item: history[i],
                    dateText: formatFullDate(history[i].dateTime),
                    onTapStatus: () => onToggleHistoryStatus(i),
                  ),
                  if (i != history.length - 1) const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Rak kontrasepsi: satu baris 4 jenis di atas papan putih.
class _ContraceptionShelfCard extends StatelessWidget {
  final TextStyle Function(double, FontWeight, {Color color, double? height})
  fontBuilder;

  const _ContraceptionShelfCard({required this.fontBuilder});

  static const Color _navy = Color(0xFF011837);
  static const Color _frameBg = Color(0xFFFFDE5E);
  static const Color _pink = Color(0xFFFD36AB);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
      decoration: BoxDecoration(
        color: _frameBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _CategorySection(
            badgeLabel: ContraceptionCategory.hormonal.label.toUpperCase(),
            badgeColor: _navy,
            items: ContraceptionMethod.byCategory(
              ContraceptionCategory.hormonal,
            ),
            fontBuilder: fontBuilder,
          ),
          const SizedBox(height: 20),
          _CategorySection(
            badgeLabel: ContraceptionCategory.penghalangFisik.label
                .toUpperCase(),
            badgeColor: _pink,
            items: ContraceptionMethod.byCategory(
              ContraceptionCategory.penghalangFisik,
            ),
            fontBuilder: fontBuilder,
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String badgeLabel;
  final Color badgeColor;
  final List<ContraceptionMethod> items;
  final TextStyle Function(double, FontWeight, {Color color, double? height})
  fontBuilder;

  const _CategorySection({
    required this.badgeLabel,
    required this.badgeColor,
    required this.items,
    required this.fontBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Text(
            badgeLabel,
            textAlign: TextAlign.center,
            style: fontBuilder(11, FontWeight.w800, color: Colors.white),
          ),
        ),
        const SizedBox(height: 10),
        for (var start = 0; start < items.length; start += 4) ...[
          if (start > 0) const SizedBox(height: 12),
          _shelf(items.skip(start).take(4).toList()),
        ],
      ],
    );
  }

  Widget _shelf(List<ContraceptionMethod> row) {
    return Stack(
      children: [
        // Papan putih di belakang ikon
        Positioned(
          left: 0,
          right: 0,
          top: 14,
          height: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: i < row.length
                    ? _CatalogTile(method: row[i], fontBuilder: fontBuilder)
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ],
    );
  }
}

class _CatalogTile extends StatelessWidget {
  final ContraceptionMethod method;
  final TextStyle Function(double, FontWeight, {Color color, double? height})
  fontBuilder;

  const _CatalogTile({required this.method, required this.fontBuilder});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 76,
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _MethodArtworkPainter(method: method),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            method.label,
            textAlign: TextAlign.center,
            style: fontBuilder(
              10,
              FontWeight.w800,
              color: const Color(0xFF011837),
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

/// Ilustrasi bergaya stiker, digambar di kanvas acuan 80 x 80.
class _MethodArtworkPainter extends CustomPainter {
  final ContraceptionMethod method;

  const _MethodArtworkPainter({required this.method});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFF2698F);
  static const Color _pinkLight = Color(0xFFFFA9C0);
  static const Color _blue = Color(0xFF5FB4E8);
  static const Color _blueLight = Color(0xFFA9E2F7);
  static const Color _teal = Color(0xFF8AD3C8);
  static const Color _purple = Color(0xFF9B6BD6);
  static const Color _copper = Color(0xFFD9822B);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  RRect _rr(double l, double t, double r, double b, double radius) =>
      RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

  /// Isi warna lalu garis tepi navy.
  void _shape(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, _fill(color));
    canvas.drawPath(path, _line(_navy, 2.4));
  }

  void _box(Canvas canvas, RRect rect, Color color) =>
      _shape(canvas, Path()..addRRect(rect), color);

  void _rotate(Canvas canvas, double angle) {
    canvas.translate(40, 40);
    canvas.rotate(angle);
    canvas.translate(-40, -40);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 80, size.height / 80);

    switch (method) {
      case ContraceptionMethod.pilKB:
        _rotate(canvas, -0.55);
        _box(canvas, _rr(6, 22, 74, 58, 7), _blue);
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 6; col++) {
            canvas.drawCircle(
              Offset(15.0 + col * 10, 30.0 + row * 10),
              3.6,
              _fill(Colors.white),
            );
          }
        }

      case ContraceptionMethod.pilProgestin:
        canvas.drawCircle(const Offset(40, 40), 34, _fill(_teal));
        canvas.drawCircle(const Offset(40, 44), 22, _fill(_navy));
        canvas.drawCircle(const Offset(40, 40), 22, _fill(Colors.white));
        canvas.drawCircle(const Offset(40, 40), 22, _line(_navy, 2.4));
        canvas.drawLine(
          const Offset(27, 47),
          const Offset(53, 33),
          _line(const Color(0xFFB8C2D1), 3.5),
        );

      case ContraceptionMethod.kbSuntik:
        _rotate(canvas, 0.75);
        // Pendorong
        _box(canvas, _rr(37, 6, 43, 22, 1), _blueLight);
        _box(canvas, _rr(30, 2, 50, 8, 3), _blue);
        // Jarum
        canvas.drawLine(
          const Offset(40, 60),
          const Offset(40, 79),
          _line(_navy, 2),
        );
        _box(canvas, _rr(35, 56, 45, 64, 2), _blue);
        // Tabung dan cairan
        _box(canvas, _rr(31, 22, 49, 58, 3), Colors.white);
        canvas.drawRect(const Rect.fromLTRB(33, 37, 47, 56), _fill(_purple));
        for (var y = 29.0; y <= 50; y += 7) {
          canvas.drawLine(Offset(32, y), Offset(39, y), _line(_navy, 1.5));
        }
        _box(canvas, _rr(25, 18, 55, 24, 3), _blue);

      case ContraceptionMethod.iudHormonal:
      case ContraceptionMethod.iudNonhormonal:
        final isCopper = method == ContraceptionMethod.iudNonhormonal;
        canvas.drawCircle(const Offset(40, 40), 34, _fill(_teal));
        // Benang
        canvas.drawPath(
          Path()
            ..moveTo(38, 60)
            ..quadraticBezierTo(36, 70, 30, 77)
            ..moveTo(42, 60)
            ..quadraticBezierTo(42, 70, 39, 78),
          _line(_navy, 1.8),
        );
        // Bentuk huruf T
        _box(canvas, _rr(36, 20, 44, 62, 4), const Color(0xFFF1F3F7));
        _box(canvas, _rr(14, 15, 66, 24, 4.5), const Color(0xFFF1F3F7));
        if (isCopper) {
          // Lilitan tembaga
          for (var y = 29.0; y <= 53; y += 4.5) {
            canvas.drawLine(
              Offset(35, y + 2),
              Offset(45, y),
              _line(_copper, 3),
            );
          }
          _box(canvas, _rr(17, 14, 26, 25, 2), _copper);
          _box(canvas, _rr(54, 14, 63, 25, 2), _copper);
        } else {
          _box(canvas, _rr(33, 28, 47, 52, 6), _pink);
        }

      case ContraceptionMethod.kondom:
        final body = Path()
          ..moveTo(21, 66)
          ..lineTo(25, 34)
          ..quadraticBezierTo(27, 18, 35, 16)
          ..quadraticBezierTo(34, 4, 40, 4)
          ..quadraticBezierTo(46, 4, 45, 16)
          ..quadraticBezierTo(53, 18, 55, 34)
          ..lineTo(59, 66)
          ..close();
        _shape(canvas, body, _blueLight);
        _box(canvas, _rr(14, 63, 66, 75, 6), _blue);
        canvas.drawLine(
          const Offset(31, 32),
          const Offset(29, 52),
          _line(Colors.white, 4),
        );

      case ContraceptionMethod.spermisida:
        _rotate(canvas, -0.45);
        final tube = Path()
          ..moveTo(24, 10)
          ..lineTo(56, 10)
          ..quadraticBezierTo(55, 45, 50, 62)
          ..lineTo(30, 62)
          ..quadraticBezierTo(25, 45, 24, 10)
          ..close();
        _shape(canvas, tube, _pinkLight);
        _box(canvas, _rr(22, 5, 58, 13, 2), _pink);
        _box(canvas, _rr(31, 62, 49, 75, 3), Colors.white);
        // Gambar tetesan di badan tube
        canvas.drawPath(
          Path()
            ..moveTo(40, 24)
            ..quadraticBezierTo(51, 38, 40, 42)
            ..quadraticBezierTo(29, 38, 40, 24)
            ..close(),
          _fill(Colors.white),
        );

      case ContraceptionMethod.diafragmaCervicalCap:
        canvas.drawCircle(
          const Offset(40, 40),
          34,
          _fill(const Color(0xFFFFF0B8)),
        );
        // Cincin tepi
        final rim = Path()..addOval(const Rect.fromLTRB(8, 38, 72, 66));
        _shape(canvas, rim, _pink);
        final dome = Path()
          ..moveTo(17, 49)
          ..cubicTo(17, 10, 63, 10, 63, 49)
          ..quadraticBezierTo(40, 61, 17, 49)
          ..close();
        _shape(canvas, dome, _pinkLight);
        canvas.drawArc(
          const Rect.fromLTRB(24, 23, 52, 52),
          3.35,
          1.1,
          false,
          _line(Colors.white, 4),
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MethodArtworkPainter oldDelegate) =>
      method != oldDelegate.method;
}

class _HistoryRow extends StatelessWidget {
  final ContraceptionHistoryItem item;
  final String dateText;
  final VoidCallback onTapStatus;

  const _HistoryRow({
    required this.item,
    required this.dateText,
    required this.onTapStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = item.status == HistoryStatus.selesai;
    final badgeBg = isDone ? const Color(0xFFE7F5EE) : const Color(0xFFFFEFF6);
    final badgeFg = isDone ? const Color(0xFF157347) : const Color(0xFFE85D9A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE5ECF5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1E3B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF475B77),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTapStatus,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.status.label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: badgeFg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
