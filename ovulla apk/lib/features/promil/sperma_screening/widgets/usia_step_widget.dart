import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class UsiaStepWidget extends StatefulWidget {
  final SpermaStepConfig base;
  const UsiaStepWidget({super.key, required this.base});

  @override
  State<UsiaStepWidget> createState() => _UsiaStepWidgetState();
}

class _UsiaStepWidgetState extends State<UsiaStepWidget> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _seamOutline = SpermaStepPalette.pageBg;
  static const double _cardWidth = 170;
  static const double _cardHeight = 68;

  // Segitiga lebih dalam & mendorong tepi kiri kartu navy
  static const double _pointerWidth = 28;
  static const double _pointerHeight = 32;
  static const double _pointerOverlap = 8;

  // Jarak antar angka & sebaran guliran
  static const double _itemExtent = 84;

  late final FixedExtentScrollController _wheel;
  final TextEditingController _textCtrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _editing = false;
  late int _selected;

  int get _min => widget.base.question.minValue.round();
  int get _max => widget.base.question.maxValue.round();
  int get _count => (_max - _min + 1).clamp(1, 200);

  @override
  void initState() {
    super.initState();
    final initial = (widget.base.value ?? 30).round().clamp(_min, _max);
    _selected = initial - _min;
    _wheel = FixedExtentScrollController(initialItem: _selected);
    _textCtrl.text = initial.toString();
  }

  @override
  void dispose() {
    _wheel.dispose();
    _textCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startEdit() {
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      _textCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _textCtrl.text.length,
      );
    });
  }

  void _commitEdit({bool submit = false}) {
    final parsed = int.tryParse(_textCtrl.text.trim());
    if (parsed != null) {
      final clamped = parsed.clamp(_min, _max);
      final idx = clamped - _min;
      setState(() {
        _selected = idx;
        _editing = false;
      });
      _textCtrl.text = clamped.toString();
      widget.base.onChanged(clamped.toDouble());
      if (_wheel.hasClients) _wheel.jumpToItem(idx);
    } else {
      setState(() => _editing = false);
    }
    _focus.unfocus();
    if (submit) widget.base.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight.isFinite ? constraints.maxHeight : 420,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Kartu tengah (tap untuk mengetik)
              GestureDetector(
                onTap: _editing ? null : _startEdit,
                child: Container(
                  width: _cardWidth,
                  height: _cardHeight,
                  decoration: BoxDecoration(
                    color: _navy,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),

              // Roda angka menyebar dari atas dengan jarak antar angka lebih lega
              IgnorePointer(
                ignoring: _editing,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.04, 0.94, 1.0],
                  ).createShader(r),
                  child: ListWheelScrollView.useDelegate(
                    controller: _wheel,
                    itemExtent: _itemExtent,
                    diameterRatio: 3.2,
                    squeeze: 0.88,
                    perspective: 0.0014,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (idx) {
                      HapticFeedback.selectionClick();
                      setState(() => _selected = idx);
                      final val = _min + idx;
                      _textCtrl.text = val.toString();
                      widget.base.onChanged(val.toDouble());
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: _count,
                      builder: (_, idx) {
                        final diff = (idx - _selected).abs();
                        final isCenter = diff == 0;
                        if (isCenter && _editing) {
                          return const SizedBox(height: _itemExtent);
                        }

                        final double size = switch (diff) {
                          0 => 42,
                          1 => 27,
                          2 => 20,
                          _ => 16,
                        };
                        final FontWeight weight = switch (diff) {
                          0 || 1 => FontWeight.w800,
                          2 => FontWeight.w600,
                          _ => FontWeight.w500,
                        };
                        final Color color = switch (diff) {
                          0 => Colors.white,
                          1 => _navy,
                          2 => _navy.withValues(alpha: 0.52),
                          _ => _navy.withValues(alpha: 0.28),
                        };

                        return GestureDetector(
                          onTap: isCenter ? _startEdit : null,
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            height: _itemExtent,
                            child: Center(
                              child: Text(
                                '${_min + idx}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: size,
                                  fontWeight: weight,
                                  color: color,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Segitiga penunjuk: sejajar tengah kartu & mendorong sisi kiri navy
              IgnorePointer(
                child: Transform.translate(
                  offset: Offset(
                    -(_cardWidth / 2) - (_pointerWidth / 2) + _pointerOverlap,
                    0,
                  ),
                  child: CustomPaint(
                    size: const Size(_pointerWidth, _pointerHeight),
                    painter: _PointerPainter(
                      color: _pink,
                      outlineColor: _seamOutline,
                    ),
                  ),
                ),
              ),

              // Input ketik langsung di dalam kotak tengah
              if (_editing)
                SizedBox(
                  width: _cardWidth - 28,
                  child: TextField(
                    controller: _textCtrl,
                    focusNode: _focus,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    cursorColor: _pink,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onSubmitted: (_) => _commitEdit(submit: true),
                    onTapOutside: (_) => _commitEdit(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter({required this.color, required this.outlineColor});

  final Color color;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) =>
      old.color != color || old.outlineColor != outlineColor;
}
