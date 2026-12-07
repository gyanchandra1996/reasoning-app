import 'dart:math';
import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveMirrorWaterStudio extends StatefulWidget {
  final String mode; // 'mirror' or 'water'
  final String label;

  const InteractiveMirrorWaterStudio({
    super.key,
    required this.mode,
    required this.label,
  });

  @override
  State<InteractiveMirrorWaterStudio> createState() =>
      _InteractiveMirrorWaterStudioState();
}

class _InteractiveMirrorWaterStudioState
    extends State<InteractiveMirrorWaterStudio> {
  bool _previewFlip = false;

  @override
  void didUpdateWidget(covariant InteractiveMirrorWaterStudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) _previewFlip = false;
  }

  @override
  Widget build(BuildContext context) {
    final isMirror = widget.mode == 'mirror';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArenaTheme.borderLight),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isMirror ? Icons.flip_rounded : Icons.water_rounded,
                size: 18,
                color: ArenaTheme.accentOrange,
              ),
              const SizedBox(width: 6),
              Text(
                isMirror ? 'Mirror Reflection Studio' : 'Water Inversion Studio',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _previewFlip = !_previewFlip),
                icon: const Icon(Icons.rotate_90_degrees_ccw_rounded, size: 16),
                label: Text(_previewFlip ? 'Original' : 'Test Flip'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  transformAlignment: Alignment.center,
                  transform: _previewFlip
                      ? (isMirror
                          ? (Matrix4.identity()..scale(-1.0, 1.0, 1.0))
                          : (Matrix4.identity()..scale(1.0, -1.0, 1.0)))
                      : Matrix4.identity(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ArenaTheme.accentOrange, width: 2),
                    ),
                    child: Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: ArenaTheme.textDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  width: 3,
                  height: 75,
                  color: ArenaTheme.primaryBlue.withOpacity(0.5),
                ),
                const SizedBox(width: 14),
                const Text(
                  '?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: ArenaTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InteractiveDice3DWidget extends StatefulWidget {
  final int front;
  final int top;
  final int right;

  const InteractiveDice3DWidget({
    super.key,
    required this.front,
    required this.top,
    required this.right,
  });

  @override
  State<InteractiveDice3DWidget> createState() => _InteractiveDice3DWidgetState();
}

class _InteractiveDice3DWidgetState extends State<InteractiveDice3DWidget> {
  late int _front;
  late int _top;
  late int _right;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(covariant InteractiveDice3DWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.front != widget.front) _reset();
  }

  void _reset() {
    _front = widget.front;
    _top = widget.top;
    _right = widget.right;
  }

  void _rotateRight() {
    setState(() {
      final oldFront = _front;
      _front = 7 - _right;
      _right = oldFront;
    });
  }

  void _rotateLeft() {
    setState(() {
      final oldFront = _front;
      _front = _right;
      _right = 7 - oldFront;
    });
  }

  void _rotateUp() {
    setState(() {
      final oldFront = _front;
      _front = 7 - _top;
      _top = oldFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArenaTheme.borderLight),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.casino_rounded, size: 18, color: ArenaTheme.primaryPurple),
              const SizedBox(width: 6),
              const Text(
                '3D Cube & Dice Explorer',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton(onPressed: () => setState(_reset), child: const Text('Reset')),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 125,
                height: 125,
                child: CustomPaint(
                  painter: _IsometricDicePainter(
                    front: _front,
                    top: _top,
                    right: _right,
                  ),
                ),
              ),
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _rotateUp,
                    icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                    label: const Text('Tilt Up'),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _rotateLeft,
                        child: const Icon(Icons.rotate_left_rounded, size: 18),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        onPressed: _rotateRight,
                        child: const Icon(Icons.rotate_right_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Visible: Front=$_front • Top=$_top • Right=$_right',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: ArenaTheme.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class _IsometricDicePainter extends CustomPainter {
  final int front;
  final int top;
  final int right;
  _IsometricDicePainter({required this.front, required this.top, required this.right});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width * 0.44;
    final cx = size.width * 0.45;
    final cy = size.height * 0.62;
    const dx = 22.0;
    const dy = -18.0;

    final frontRect = Rect.fromCenter(center: Offset(cx, cy), width: s, height: s);
    final tl = frontRect.topLeft;
    final tr = frontRect.topRight;
    final br = frontRect.bottomRight;

    // Top face
    final topPath = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tl.dx + dx, tl.dy + dy)
      ..lineTo(tr.dx + dx, tr.dy + dy)
      ..lineTo(tr.dx, tr.dy)
      ..close();

    // Right face
    final rightPath = Path()
      ..moveTo(tr.dx, tr.dy)
      ..lineTo(tr.dx + dx, tr.dy + dy)
      ..lineTo(br.dx + dx, br.dy + dy)
      ..lineTo(br.dx, br.dy)
      ..close();

    final border = Paint()
      ..color = const Color(0xFF4C1D95)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    canvas.drawPath(topPath, Paint()..color = const Color(0xFFEDE9FE));
    canvas.drawPath(topPath, border);

    canvas.drawPath(rightPath, Paint()..color = const Color(0xFFDDD6FE));
    canvas.drawPath(rightPath, border);

    canvas.drawRect(frontRect, Paint()..color = Colors.white);
    canvas.drawRect(frontRect, border);

    _drawNumber(canvas, '$front', frontRect.center, 22);
    _drawNumber(canvas, '$top', Offset(cx + dx * 0.5, tl.dy + dy * 0.5), 14);
    _drawNumber(canvas, '$right', Offset(tr.dx + dx * 0.5, cy + dy * 0.5), 14);
  }

  void _drawNumber(Canvas canvas, String text, Offset center, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: ArenaTheme.primaryPurple,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _IsometricDicePainter oldDelegate) =>
      oldDelegate.front != front || oldDelegate.top != top || oldDelegate.right != right;
}

class InteractivePaperFoldWidget extends StatefulWidget {
  final int folds;
  final String pattern;

  const InteractivePaperFoldWidget({
    super.key,
    required this.folds,
    required this.pattern,
  });

  @override
  State<InteractivePaperFoldWidget> createState() =>
      _InteractivePaperFoldWidgetState();
}

class _InteractivePaperFoldWidgetState
    extends State<InteractivePaperFoldWidget> {
  int _step = 0; // 0: full, 1: fold 1, 2: fold 2 + punch

  @override
  Widget build(BuildContext context) {
    final labels = ['Full Sheet', 'Fold 1 (Half)', 'Fold 2 + Punch'];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArenaTheme.borderLight),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.layers_rounded, size: 18, color: ArenaTheme.accentOrange),
              const SizedBox(width: 6),
              const Text(
                'Paper Fold & Punch Stepper',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                labels[_step],
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ArenaTheme.accentOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 105,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _step == 0 ? 110 : 58,
                height: _step < 2 ? 96 : 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ArenaTheme.accentOrange, width: 2),
                ),
                child: Stack(
                  children: [
                    if (_step == 2)
                      const Positioned(
                        left: 10,
                        top: 10,
                        child: Icon(Icons.circle, size: 14, color: ArenaTheme.primaryBlue),
                      ),
                    Center(
                      child: Text(
                        _step == 0 ? '1 Layer' : _step == 1 ? '2 Layers' : '4 Layers',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: ArenaTheme.accentOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Slider(
            value: _step.toDouble(),
            min: 0,
            max: 2,
            divisions: 2,
            label: labels[_step],
            onChanged: (v) => setState(() => _step = v.round()),
          ),
        ],
      ),
    );
  }
}

class NonVerbalFigureStudio extends StatelessWidget {
  final String kind;
  const NonVerbalFigureStudio({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 145,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArenaTheme.borderLight),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: CustomPaint(
        painter: _NonVerbalFigurePainter(kind: kind),
      ),
    );
  }
}

class _NonVerbalFigurePainter extends CustomPainter {
  final String kind;
  _NonVerbalFigurePainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = ArenaTheme.primaryBlue
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final cx = size.width / 2;
    final cy = size.height / 2;

    if (kind == 'count_triangles_4') {
      final top = Offset(cx, 12);
      final left = Offset(cx - 75, size.height - 12);
      final right = Offset(cx + 75, size.height - 12);
      final path = Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close();
      canvas.drawPath(path, p);
      for (int i = 1; i <= 3; i++) {
        final bx = left.dx + (right.dx - left.dx) * (i / 4.0);
        canvas.drawLine(top, Offset(bx, left.dy), p);
      }
    } else if (kind == 'count_squares_3x3') {
      const s = 96.0;
      final origin = Offset(cx - s / 2, cy - s / 2);
      for (int i = 0; i <= 3; i++) {
        final step = s * (i / 3.0);
        canvas.drawLine(origin + Offset(step, 0), origin + Offset(step, s), p);
        canvas.drawLine(origin + Offset(0, step), origin + Offset(s, step), p);
      }
    } else if (kind == 'embedded_z') {
      final rect = Rect.fromCenter(center: Offset(cx, cy), width: 92, height: 92);
      canvas.drawRect(rect, p);
      canvas.drawLine(rect.topLeft, rect.bottomRight, p);
      canvas.drawLine(rect.topRight, rect.bottomLeft, p);
      canvas.drawLine(Offset(rect.left, cy), Offset(rect.right, cy), p);
    } else if (kind == 'arrow_series') {
      const dirs = [0.0, pi / 2, pi];
      for (int i = 0; i < 3; i++) {
        final x = size.width * (0.2 + i * 0.25);
        canvas.save();
        canvas.translate(x, cy);
        canvas.rotate(dirs[i]);
        canvas.drawLine(const Offset(0, 22), const Offset(0, -22), p);
        canvas.drawLine(const Offset(0, -22), const Offset(-8, -12), p);
        canvas.drawLine(const Offset(0, -22), const Offset(8, -12), p);
        canvas.restore();
      }
      final tp = TextPainter(
        text: const TextSpan(
          text: '?',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ArenaTheme.accentOrange),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width * 0.85 - tp.width / 2, cy - tp.height / 2));
    } else {
      // Quadrant completion / dot / analogy visual
      canvas.drawCircle(Offset(cx, cy), 48, p);
      canvas.drawLine(Offset(cx - 48, cy), Offset(cx + 48, cy), p);
      canvas.drawLine(Offset(cx, cy - 48), Offset(cx, cy + 48), p);
      canvas.drawCircle(Offset(cx - 24, cy - 24), 5, Paint()..color = ArenaTheme.accentOrange);
      canvas.drawCircle(Offset(cx + 24, cy - 24), 5, Paint()..color = ArenaTheme.accentOrange);
      canvas.drawCircle(Offset(cx - 24, cy + 24), 5, Paint()..color = ArenaTheme.accentOrange);
    }
  }

  @override
  bool shouldRepaint(covariant _NonVerbalFigurePainter oldDelegate) =>
      oldDelegate.kind != kind;
}
