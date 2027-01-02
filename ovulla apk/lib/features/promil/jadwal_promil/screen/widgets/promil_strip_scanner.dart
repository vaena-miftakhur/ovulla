import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

/// Layar scan strip tes: kamera langsung, contoh strip, flash, dan galeri.
/// Mengembalikan path foto lewat Navigator.pop.
class PromilStripScanner extends StatefulWidget {
  final String title;

  /// Tulisan pada pegangan strip contoh, misalnya 'hCG'.
  final String stripLabel;

  const PromilStripScanner({
    super.key,
    required this.title,
    required this.stripLabel,
  });

  @override
  State<PromilStripScanner> createState() => _PromilStripScannerState();
}

class _PromilStripScannerState extends State<PromilStripScanner>
    with WidgetsBindingObserver {
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _dark = Color(0xFF0E131B);

  final ImagePicker _picker = ImagePicker();
  CameraController? _controller;
  bool _starting = false;
  bool _busy = false;
  bool _flashOn = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      // Lepas kamera saat aplikasi tidak aktif
      final c = _controller;
      if (c == null || !c.value.isInitialized) return;
      setState(() {
        _controller = null;
        _flashOn = false;
      });
      c.dispose();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _startCamera();
    }
  }

  Future<void> _startCamera() async {
    if (_starting) return;
    _starting = true;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
    } catch (_) {
      await controller?.dispose();
      if (mounted) {
        setState(() {
          _error = 'Kamera tidak bisa dibuka. Cek izin kamera, '
              'atau pilih foto dari galeri.';
        });
      }
    } finally {
      _starting = false;
    }
  }

  Future<void> _toggleFlash() async {
    final c = _controller;
    if (c == null) return;
    final next = !_flashOn;
    try {
      await c.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashOn = next);
    } catch (_) {
      _showMessage('Flash tidak tersedia di perangkat ini.');
    }
  }

  Future<void> _takePhoto() async {
    final c = _controller;
    if (c == null || _busy) return;
    setState(() => _busy = true);
    try {
      final file = await c.takePicture();
      if (mounted) Navigator.pop(context, file.path);
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      _showMessage('Foto gagal diambil, coba lagi.');
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (file != null) {
        Navigator.pop(context, file.path);
        return;
      }
    } catch (_) {
      _showMessage('Galeri tidak bisa dibuka.');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  TextStyle _font(double size, FontWeight weight, [Color color = Colors.white]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

  Widget _buildPreview() {
    final c = _controller;
    final previewSize = c?.value.previewSize;
    if (c == null || previewSize == null) {
      return ColoredBox(
        color: _dark,
        child: Align(
          alignment: const Alignment(0, 0.4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: _error == null
                ? const CircularProgressIndicator(color: _pink)
                : Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: _font(13, FontWeight.w600),
                  ),
          ),
        ),
      );
    }
    // Memenuhi layar tanpa gepeng, titik tengah foto = tengah bingkai
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: previewSize.height,
          height: previewSize.width,
          child: CameraPreview(c),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      appBar: AppBar(
        backgroundColor: _dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.title, style: _font(17, FontWeight.w700)),
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final frame = Rect.fromCenter(
                  center: Offset(box.maxWidth / 2, box.maxHeight / 2),
                  width: box.maxWidth - 32,
                  height: 72,
                );
                return Stack(
                  children: [
                    Positioned.fill(child: _buildPreview()),
                    Positioned.fill(
                      child: CustomPaint(painter: _FramePainter(frame)),
                    ),
                    // Contoh strip persis di atas bingkai scan
                    Positioned(
                      left: frame.left,
                      width: frame.width,
                      bottom: box.maxHeight - frame.top + 14,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Contoh posisi strip',
                            style: _font(12, FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          CustomPaint(
                            size: Size(frame.width, 58),
                            painter: _StripPainter(widget.stripLabel),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      top: frame.bottom + 14,
                      child: Text(
                        'Letakkan stripmu di dalam bingkai. Ujung MAX di kiri, '
                        'samakan dengan contoh.',
                        textAlign: TextAlign.center,
                        style: _font(12.5, FontWeight.w600),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _RoundAction(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri',
                    onTap: _busy ? null : _pickFromGallery,
                  ),
                  Semantics(
                    button: true,
                    label: 'Ambil foto',
                    child: GestureDetector(
                      onTap: _takePhoto,
                      child: Container(
                        width: 74,
                        height: 74,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _pink,
                          ),
                          child: _busy
                              ? const Padding(
                                  padding: EdgeInsets.all(18),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                  _RoundAction(
                    icon: _flashOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    label: 'Flash',
                    active: _flashOn,
                    onTap: _controller == null ? null : _toggleFlash,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: active ? const Color(0xFFFD36AB) : Colors.white12,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Icon(icon, color: Colors.white, size: 24),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Area gelap di luar bingkai scan
class _FramePainter extends CustomPainter {
  final Rect frame;

  const _FramePainter(this.frame);

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(frame, const Radius.circular(14));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(hole),
      Paint()..color = Colors.black.withValues(alpha: 0.62),
    );
    canvas.drawRRect(
      hole,
      Paint()
        ..color = const Color(0xFFFD36AB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}

/// Strip tes: ujung MAX, garis T dan C, lalu pegangan pink
class _StripPainter extends CustomPainter {
  final String label;

  const _StripPainter(this.label);

  static const Color _ink = Color(0xFF111111);
  static const Color _line = Color(0xFFB0215F);

  void _text(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const top = 18.0;
    const h = 36.0;
    const mid = top + h / 2;

    final body = RRect.fromLTRBR(0, top, w, top + h, const Radius.circular(3));
    canvas.drawRRect(
      body.shift(const Offset(0, 3)),
      Paint()..color = Colors.black38,
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFDFBFC));

    // Penanda batas celup: blok, panah, tulisan MAX
    final ink = Paint()..color = _ink;
    canvas.drawRect(Rect.fromLTWH(w * 0.045, top + 4, w * 0.025, h - 8), ink);
    canvas.drawRect(Rect.fromLTWH(w * 0.095, mid - 2, w * 0.045, 4), ink);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.078, mid)
        ..lineTo(w * 0.103, mid - 7)
        ..lineTo(w * 0.103, mid + 7)
        ..close(),
      ink,
    );
    _text(canvas, 'MAX', Offset(w * 0.205, mid - 7), 11, _ink);
    _text(canvas, 'MAX', Offset(w * 0.205, mid + 7), 11, _ink);

    // Garis T (tipis warnanya) dan C (jelas)
    final tx = w * 0.39;
    final cx = w * 0.47;
    canvas.drawRect(
      Rect.fromLTWH(tx - 2.5, top, 5, h),
      Paint()..color = _line.withValues(alpha: 0.4),
    );
    canvas.drawRect(Rect.fromLTWH(cx - 2.5, top, 5, h), Paint()..color = _line);
    _text(canvas, 'T', Offset(tx, 8), 12, Colors.white);
    _text(canvas, 'C', Offset(cx, 8), 12, Colors.white);

    // Pegangan pink
    final handle = Rect.fromLTRB(w * 0.58, top, w, top + h);
    canvas.drawRect(handle, Paint()..color = const Color(0xFFFD36AB));
    canvas.save();
    canvas.clipRect(handle);
    for (var row = 0; row < 2; row++) {
      for (var i = 0; i < 5; i++) {
        _text(
          canvas,
          label,
          Offset(
            handle.left + 24 + i * 54 + row * 27,
            top + 10 + row * 16,
          ),
          10,
          Colors.white,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.label != label;
}