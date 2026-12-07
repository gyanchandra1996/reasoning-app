import 'dart:math';
import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveDirectionGrid extends StatefulWidget {
  final int targetX;
  final int targetY;

  const InteractiveDirectionGrid({
    super.key,
    required this.targetX,
    required this.targetY,
  });

  @override
  State<InteractiveDirectionGrid> createState() => _InteractiveDirectionGridState();
}

class _InteractiveDirectionGridState extends State<InteractiveDirectionGrid> {
  final List<Offset> _trail = [Offset.zero];

  Offset get _current => _trail.last;

  void _step(double dx, double dy) {
    final next = Offset(
      (_current.dx + dx).clamp(-15, 15),
      (_current.dy + dy).clamp(-15, 15),
    );
    setState(() => _trail.add(next));
  }

  String _compassDirection(Offset p) {
    if (p.dx == 0 && p.dy == 0) return 'Origin (Start)';
    final ns = p.dy > 0 ? 'North' : (p.dy < 0 ? 'South' : '');
    final ew = p.dx > 0 ? 'East' : (p.dx < 0 ? 'West' : '');
    if (ns.isNotEmpty && ew.isNotEmpty) return '$ns-$ew';
    return ns.isNotEmpty ? ns : ew;
  }

  @override
  Widget build(BuildContext context) {
    final dist = sqrt(_current.dx * _current.dx + _current.dy * _current.dy);
    final dir = _compassDirection(_current);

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
              const Icon(Icons.explore_rounded, size: 18, color: ArenaTheme.primaryBlue),
              const SizedBox(width: 6),
              const Text(
                'Compass Grid Simulator',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() {
                  _trail
                    ..clear()
                    ..add(Offset.zero);
                }),
                child: const Text('Reset'),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  height: 165,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ArenaTheme.borderLight),
                  ),
                  child: CustomPaint(
                    painter: _DirectionGridPainter(trail: _trail),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _arrowBtn(Icons.keyboard_arrow_up_rounded, 'N', () => _step(0, 1)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _arrowBtn(Icons.keyboard_arrow_left_rounded, 'W', () => _step(-1, 0)),
                        const SizedBox(width: 6),
                        _arrowBtn(Icons.keyboard_arrow_right_rounded, 'E', () => _step(1, 0)),
                      ],
                    ),
                    _arrowBtn(Icons.keyboard_arrow_down_rounded, 'S', () => _step(0, -1)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Pos: (${_current.dx.toInt()}E, ${_current.dy.toInt()}N)  •  Dist: ${dist.toStringAsFixed(1)} km  •  $dir',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: ArenaTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowBtn(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ArenaTheme.primaryBlue.withOpacity(0.4)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: ArenaTheme.primaryBlue),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: ArenaTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DirectionGridPainter extends CustomPainter {
  final List<Offset> trail;
  _DirectionGridPainter({required this.trail});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;

    const step = 18.0;
    final cx = size.width / 2;
    final cy = size.height / 2;

    for (double x = cx % step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = cy % step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Axes
    final axisPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(cx, 6), Offset(cx, size.height - 6), axisPaint);
    canvas.drawLine(Offset(6, cy), Offset(size.width - 6, cy), axisPaint);

    // Path
    if (trail.length > 1) {
      final pathPaint = Paint()
        ..color = ArenaTheme.primaryBlue
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final p = Path();
      for (int i = 0; i < trail.length; i++) {
        final pt = Offset(cx + trail[i].dx * 12, cy - trail[i].dy * 12);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(p, pathPaint);

      // Displacement vector
      final last = Offset(cx + trail.last.dx * 12, cy - trail.last.dy * 12);
      final dispPaint = Paint()
        ..color = ArenaTheme.accentOrange
        ..strokeWidth = 1.8;
      canvas.drawLine(Offset(cx, cy), last, dispPaint);
    }

    // Start & current dots
    canvas.drawCircle(Offset(cx, cy), 4.5, Paint()..color = ArenaTheme.accentTeal);
    final cur = Offset(cx + trail.last.dx * 12, cy - trail.last.dy * 12);
    canvas.drawCircle(cur, 5.5, Paint()..color = ArenaTheme.accentOrange);
  }

  @override
  bool shouldRepaint(covariant _DirectionGridPainter oldDelegate) => true;
}
