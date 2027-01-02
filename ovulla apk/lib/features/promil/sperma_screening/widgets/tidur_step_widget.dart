import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class TidurStepWidget extends StatefulWidget {
  final SpermaStepConfig base;
  const TidurStepWidget({super.key, required this.base});

  @override
  State<TidurStepWidget> createState() => _TidurStepWidgetState();
}

class _TidurStepWidgetState extends State<TidurStepWidget> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);

  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _editing = false;

  double get _min => widget.base.question.minValue;
  double get _max => widget.base.question.maxValue;

  double get _current {
    final raw = (widget.base.value ?? 7.0).clamp(_min, _max);
    return double.parse(raw.toStringAsFixed(1));
  }

  String _formatHours(double h) {
    return h == h.roundToDouble() ? h.toInt().toString() : h.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    _ctrl.text = _formatHours(_current);
  }

  @override
  void didUpdateWidget(covariant TidurStepWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing) {
      final formatted = _formatHours(_current);
      if (_ctrl.text != formatted) {
        _ctrl.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _stepBy(double delta) {
    final next = (_current + delta).clamp(_min, _max);
    HapticFeedback.selectionClick();
    final rounded = double.parse(next.toStringAsFixed(1));
    _ctrl.text = _formatHours(rounded);
    widget.base.onChanged(rounded);
  }

  void _startEdit() {
    setState(() {
      _editing = true;
      _ctrl.text = _formatHours(_current);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      _ctrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _ctrl.text.length,
      );
    });
  }

  void _commitEdit() {
    if (!_editing) return;
    final normalized = _ctrl.text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    setState(() => _editing = false);
    _focus.unfocus();

    if (parsed != null) {
      final clamped = (parsed.clamp(_min, _max) * 2).round() / 2;
      final rounded = double.parse(clamped.toStringAsFixed(1));
      _ctrl.text = _formatHours(rounded);
      widget.base.onChanged(rounded);
    } else {
      _ctrl.text = _formatHours(_current);
    }
  }

  String _sleepBadge(double hours) {
    if (hours < 6.0) return 'Kurang tidur';
    if (hours <= 9.0) return 'Durasi ideal';
    return 'Cukup panjang';
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 360,
          height: 272,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Bayangan lembut lurus di bawah bantal
              Positioned(
                bottom: 10,
                child: Container(
                  width: 280,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _navy.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              // Bantal lurus ukuran besar (warna navy #011837)
              SizedBox(
                width: 340,
                height: 232,
                child: CustomPaint(painter: _PillowPainter(navy: _navy)),
              ),
              // Angka jam di tengah bantal (bisa diketik) + tombol - / + kecil & samar
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _SoftMiniStepBtn(
                    icon: Icons.remove_rounded,
                    onTap: current > _min ? () => _stepBy(-0.5) : null,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_editing)
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            textAlign: TextAlign.center,
                            textInputAction: TextInputAction.done,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 60,
                              fontWeight: FontWeight.w800,
                              color: _pink,
                              height: 1.0,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 2),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _commitEdit(),
                            onTapOutside: (_) => _commitEdit(),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: _startEdit,
                          child: Text(
                            _formatHours(current),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 64,
                              fontWeight: FontWeight.w800,
                              color: _pink,
                              height: 1.0,
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'jam / hari',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  _SoftMiniStepBtn(
                    icon: Icons.add_rounded,
                    onTap: current < _max ? () => _stepBy(0.5) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _sleepBadge(current),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ],
    );
  }
}

class _SoftMiniStepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _SoftMiniStepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: enabled ? 0.10 : 0.04),
          border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.22 : 0.09),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: Colors.white.withValues(alpha: enabled ? 0.45 : 0.18),
        ),
      ),
    );
  }
}

class _PillowPainter extends CustomPainter {
  final Color navy;
  const _PillowPainter({required this.navy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(32, 28)
      ..quadraticBezierTo(w * 0.5, 5, w - 32, 28)
      ..quadraticBezierTo(w - 12, h * 0.5, w - 32, h - 28)
      ..quadraticBezierTo(w * 0.5, h - 5, 32, h - 28)
      ..quadraticBezierTo(12, h * 0.5, 32, 28)
      ..close();

    // Sudut rumbai/telinga bantal kecil seperti referensi
    void drawEar(Offset c) {
      canvas.drawCircle(c, 15, Paint()..color = navy);
    }

    drawEar(const Offset(30, 30));
    drawEar(Offset(w - 30, 30));
    drawEar(Offset(30, h - 30));
    drawEar(Offset(w - 30, h - 30));

    // Badan bantal utama
    canvas.drawPath(path, Paint()..color = navy);

    // Highlight tipis di pinggir bantal
    final shadePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(path, shadePaint);

    // Garis jahitan samar di sisi kiri
    final stitchPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final y = 58.0 + i * 36.0;
      canvas.drawLine(
        Offset(36 + (i.isOdd ? 5 : 0), y),
        Offset(56 + (i.isOdd ? 5 : 0), y + math.pi * 2.4),
        stitchPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PillowPainter oldDelegate) =>
      oldDelegate.navy != navy;
}
