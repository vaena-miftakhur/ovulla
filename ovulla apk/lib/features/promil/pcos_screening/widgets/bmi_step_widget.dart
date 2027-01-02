import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

class BmiStepWidget extends StatefulWidget {
  final PcosStepConfig base;

  const BmiStepWidget({super.key, required this.base});

  @override
  State<BmiStepWidget> createState() => _BmiStepWidgetState();
}

class _BmiStepWidgetState extends State<BmiStepWidget> {
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _navy = Color(0xFF011837);
  static const Color _errorRed = Color(0xFFD92D20);

  static const double _minHeightCm = 120;
  static const double _maxHeightCm = 220;
  static const double _minWeightKg = 30;
  static const double _maxWeightKg = 180;

  late double _heightCm;
  late double _weightKg;

  late final FixedExtentScrollController _heightWheel;
  final TextEditingController _heightEditCtrl = TextEditingController();
  final TextEditingController _weightEditCtrl = TextEditingController();
  final FocusNode _heightFocus = FocusNode();
  final FocusNode _weightFocus = FocusNode();

  bool _editingHeight = false;
  bool _editingWeight = false;
  double _dragLastDx = 0;

  int get _minHeight => _minHeightCm.round();
  int get _maxHeight => _maxHeightCm.round();
  int get _heightCount => (_maxHeight - _minHeight + 1).clamp(1, 300);

  @override
  void initState() {
    super.initState();
    _heightCm = 165;
    _weightKg = 60;

    final hIdx = (_heightCm.round() - _minHeight).clamp(0, _heightCount - 1);
    _heightWheel = FixedExtentScrollController(initialItem: hIdx);
    _heightEditCtrl.text = _heightCm.round().toString();
    _weightEditCtrl.text = _weightKg.toStringAsFixed(1);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emitBmiScore();
    });
  }

  @override
  void dispose() {
    _heightWheel.dispose();
    _heightEditCtrl.dispose();
    _weightEditCtrl.dispose();
    _heightFocus.dispose();
    _weightFocus.dispose();
    super.dispose();
  }

  double _computeBmi() {
    final meters = _heightCm / 100.0;
    if (meters <= 0) return 22.0;
    return _weightKg / (meters * meters);
  }

  void _emitBmiScore() {
    final bmi = _computeBmi();
    widget.base.onSelect(bmi.round());
  }

  double? _parseNumber(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  String? _validateHeightCm(String raw) {
    final v = _parseNumber(raw);
    if (v == null) return 'Angka tidak valid';
    if (v < _minHeightCm || v > _maxHeightCm) {
      return '$_minHeight–$_maxHeight cm';
    }
    return null;
  }

  String? _validateWeightKg(String raw) {
    final v = _parseNumber(raw);
    if (v == null) return 'Angka tidak valid';
    if (v < _minWeightKg || v > _maxWeightKg) {
      return '${_minWeightKg.round()}–${_maxWeightKg.round()} kg';
    }
    return null;
  }

  void _setHeight(double val, {bool syncWheel = true}) {
    final clamped = val.clamp(_minHeightCm, _maxHeightCm);
    final rounded = clamped.round().toDouble();
    setState(() {
      _heightCm = rounded;
      if (!_editingHeight) {
        _heightEditCtrl.text = rounded.round().toString();
      }
    });
    if (syncWheel && _heightWheel.hasClients) {
      final targetIdx = (rounded.round() - _minHeight).clamp(
        0,
        _heightCount - 1,
      );
      if (_heightWheel.selectedItem != targetIdx) {
        _heightWheel.jumpToItem(targetIdx);
      }
    }
    _emitBmiScore();
  }

  void _setWeight(double val, {bool haptic = true}) {
    final clamped = (val.clamp(_minWeightKg, _maxWeightKg) * 10).round() / 10;
    if (clamped == _weightKg &&
        _weightEditCtrl.text == clamped.toStringAsFixed(1)) {
      return;
    }
    if (haptic && clamped != _weightKg) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _weightKg = clamped;
      if (!_editingWeight) {
        _weightEditCtrl.text = clamped.toStringAsFixed(1);
      }
    });
    _emitBmiScore();
  }

  void _startEditHeight() {
    setState(() {
      _editingHeight = true;
      _editingWeight = false;
      _heightEditCtrl.text = _heightCm.round().toString();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _heightFocus.requestFocus();
      _heightEditCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _heightEditCtrl.text.length,
      );
    });
  }

  void _commitHeightEdit() {
    if (!_editingHeight) return;
    final parsed = _parseNumber(_heightEditCtrl.text);
    setState(() => _editingHeight = false);
    _heightFocus.unfocus();
    if (parsed != null) {
      _setHeight(parsed, syncWheel: true);
    } else {
      _heightEditCtrl.text = _heightCm.round().toString();
    }
  }

  void _startEditWeight() {
    setState(() {
      _editingWeight = true;
      _editingHeight = false;
      _weightEditCtrl.text = _weightKg.toStringAsFixed(1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _weightFocus.requestFocus();
      _weightEditCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _weightEditCtrl.text.length,
      );
    });
  }

  void _commitWeightEdit() {
    if (!_editingWeight) return;
    final parsed = _parseNumber(_weightEditCtrl.text);
    setState(() => _editingWeight = false);
    _weightFocus.unfocus();
    if (parsed != null) {
      _setWeight(parsed, haptic: false);
    } else {
      _weightEditCtrl.text = _weightKg.toStringAsFixed(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heightError = _editingHeight
        ? _validateHeightCm(_heightEditCtrl.text)
        : null;
    final weightError = _editingWeight
        ? _validateWeightKg(_weightEditCtrl.text)
        : null;
    final bmi = _computeBmi();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // 1. TINGGI BADAN
          Text(
            'Tinggi badan (cm)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _navy.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 6),
          if (_editingHeight)
            SizedBox(
              width: 120,
              child: TextField(
                controller: _heightEditCtrl,
                focusNode: _heightFocus,
                textAlign: TextAlign.center,
                textInputAction: TextInputAction.done,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _pink,
                  height: 1.0,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  errorText: heightError,
                  errorStyle: const TextStyle(fontSize: 10, color: _errorRed),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: _navy, width: 2),
                  ),
                ),
                onSubmitted: (_) => _commitHeightEdit(),
                onTapOutside: (_) => _commitHeightEdit(),
              ),
            )
          else
            GestureDetector(
              onTap: _startEditHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                child: Text(
                  '${_heightCm.round()}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: _pink,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 82,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.16, 0.84, 1.0],
                  ).createShader(rect),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: ListWheelScrollView.useDelegate(
                      controller: _heightWheel,
                      itemExtent: 14,
                      diameterRatio: 6,
                      physics: const FixedExtentScrollPhysics(),
                      onSelectedItemChanged: (idx) {
                        HapticFeedback.selectionClick();
                        final val = (_minHeight + idx).toDouble();
                        setState(() {
                          _heightCm = val;
                          if (!_editingHeight) {
                            _heightEditCtrl.text = val.round().toString();
                          }
                        });
                        _emitBmiScore();
                      },
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: _heightCount,
                        builder: (_, idx) {
                          final val = _minHeight + idx;
                          final isMajor10 = val % 10 == 0;
                          final isMajor5 = val % 5 == 0;
                          final isSelected = val == _heightCm.round();

                          return RotatedBox(
                            quarterTurns: 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 18,
                                  child: isMajor10
                                      ? Text(
                                          '$val',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? _navy
                                                : _navy.withValues(alpha: 0.45),
                                          ),
                                        )
                                      : null,
                                ),
                                Container(
                                  width: isSelected
                                      ? 2.6
                                      : (isMajor10 ? 1.8 : 1.1),
                                  height: isMajor10 ? 28 : (isMajor5 ? 20 : 13),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _navy
                                        : _navy.withValues(
                                            alpha: isMajor10 ? 0.55 : 0.22,
                                          ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(16, 12),
                      painter: _TrianglePointerPainter(color: _pink),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 2. BERAT BADAN
          Text(
            'Berat badan (kg)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _navy.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 184,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _WeightHalfCircleScalePainter(
                        weightKg: _weightKg,
                        minWeight: _minWeightKg,
                        maxWeight: _maxWeightKg,
                        navy: _navy,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 102,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragStart: (d) =>
                        _dragLastDx = d.globalPosition.dx,
                    onHorizontalDragUpdate: (d) {
                      final dx = d.globalPosition.dx - _dragLastDx;
                      _dragLastDx = d.globalPosition.dx;
                      _setWeight(_weightKg - dx * 0.22);
                    },
                  ),
                ),
                Positioned(
                  bottom: 18,
                  child: _editingWeight
                      ? SizedBox(
                          width: 144,
                          child: TextField(
                            controller: _weightEditCtrl,
                            focusNode: _weightFocus,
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
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: _pink,
                              height: 1.0,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              errorText: weightError,
                              errorStyle: const TextStyle(
                                fontSize: 10,
                                color: _errorRed,
                              ),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: _navy, width: 2),
                              ),
                            ),
                            onSubmitted: (_) => _commitWeightEdit(),
                            onTapOutside: (_) => _commitWeightEdit(),
                          ),
                        )
                      : GestureDetector(
                          onTap: _startEditWeight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _weightKg.toStringAsFixed(1),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: _pink,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'kg',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _navy.withValues(alpha: 0.72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                Positioned(
                  bottom: 0,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(18, 13),
                      painter: _TrianglePointerPainter(color: _pink),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: PcosStepPalette.softBlueTint,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: PcosStepPalette.borderSoft),
            ),
            child: Text(
              'Perkiraan BMI: ${bmi.toStringAsFixed(1)}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePointerPainter extends CustomPainter {
  final Color color;
  const _TrianglePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TrianglePointerPainter old) => old.color != color;
}

class _WeightHalfCircleScalePainter extends CustomPainter {
  final double weightKg;
  final double minWeight;
  final double maxWeight;
  final Color navy;

  const _WeightHalfCircleScalePainter({
    required this.weightKg,
    required this.minWeight,
    required this.maxWeight,
    required this.navy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height + 28);
    final radius = math.min(size.width * 0.62, size.height * 0.84);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.15,
      math.pi * 0.70,
      false,
      Paint()
        ..color = navy.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    const double spanKg = 12.0;
    const double stepKg = 1.0;
    final startKg = (weightKg - spanKg).floorToDouble();
    final endKg = (weightKg + spanKg).ceilToDouble();

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (double w = startKg; w <= endKg; w += stepKg) {
      if (w < minWeight || w > maxWeight) continue;

      final diff = w - weightKg;
      final angle = -math.pi / 2 + (diff / spanKg) * (math.pi * 0.34);

      final isMajor5 = (w % 5 == 0);
      final isMajor10 = (w % 10 == 0);
      final tickLen = isMajor10 ? 22.0 : (isMajor5 ? 16.0 : 10.0);

      final outer = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - tickLen) * math.cos(angle),
        center.dy + (radius - tickLen) * math.sin(angle),
      );

      final isCenterTick = diff.abs() < 0.5;
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = isCenterTick
              ? navy
              : navy.withValues(alpha: isMajor10 ? 0.62 : 0.24)
          ..strokeWidth = isCenterTick ? 3.2 : (isMajor10 ? 2.0 : 1.2)
          ..strokeCap = StrokeCap.round,
      );

      if (isMajor5) {
        final isNearCenter = diff.abs() < 1.2;
        final labelPos = Offset(
          center.dx + (radius - tickLen - 18) * math.cos(angle),
          center.dy + (radius - tickLen - 18) * math.sin(angle),
        );
        textPainter.text = TextSpan(
          text: w.round().toString(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: isNearCenter ? 12 : 11,
            fontWeight: isNearCenter ? FontWeight.w800 : FontWeight.w600,
            color: isNearCenter ? navy : navy.withValues(alpha: 0.55),
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          labelPos - Offset(textPainter.width / 2, textPainter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WeightHalfCircleScalePainter old) =>
      old.weightKg != weightKg ||
      old.minWeight != minWeight ||
      old.maxWeight != maxWeight ||
      old.navy != navy;
}
