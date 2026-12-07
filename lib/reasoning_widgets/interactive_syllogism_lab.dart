import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveSyllogismLab extends StatefulWidget {
  final List<String> statements;
  final List<String> conclusions;
  final List<String> sets;
  final String relation;
  final bool showValidation;

  const InteractiveSyllogismLab({
    super.key,
    required this.statements,
    required this.conclusions,
    required this.sets,
    required this.relation,
    this.showValidation = false,
  });

  @override
  State<InteractiveSyllogismLab> createState() => _InteractiveSyllogismLabState();
}

class _InteractiveSyllogismLabState extends State<InteractiveSyllogismLab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Map<int, bool?> _conclusionVerdicts = {};
  bool _showVenn = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant InteractiveSyllogismLab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statements != widget.statements) {
      _conclusionVerdicts.clear();
      _controller
        ..reset()
        ..forward();
    } else if (!oldWidget.showValidation && widget.showValidation) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ArenaTheme.primaryPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspaces_rounded, size: 15, color: ArenaTheme.primaryPurple),
                    SizedBox(width: 5),
                    Text(
                      'Syllogism Venn Lab',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ArenaTheme.primaryPurple,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _showVenn = !_showVenn;
                    if (_showVenn) {
                      _controller
                        ..reset()
                        ..forward();
                    }
                  });
                },
                icon: Icon(
                  _showVenn ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  size: 16,
                ),
                label: Text(_showVenn ? 'Hide Venn' : 'Show Venn'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.statements.asMap().entries.map(
                (e) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: Text(
                    'Statement ${e.key + 1}: ${e.value}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ArenaTheme.textDark,
                    ),
                  ),
                ),
              ),
          if (_showVenn) ...[
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Container(
                  height: 155,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ArenaTheme.borderLight),
                  ),
                  child: CustomPaint(
                    painter: _SyllogismVennPainter(
                      sets: widget.sets,
                      relation: widget.relation,
                      progress: Curves.easeOutCubic.transform(_controller.value),
                      highlightSuccess: widget.showValidation,
                    ),
                  ),
                );
              },
            ),
          ],
          if (widget.conclusions.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Test Conclusions (Tap Follows / Does Not):',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ArenaTheme.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            ...widget.conclusions.asMap().entries.map((entry) {
              final idx = entry.key;
              final picked = _conclusionVerdicts[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ArenaTheme.borderLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${idx + 1}. ${entry.value}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _verdictPill(
                      label: 'Follows',
                      selected: picked == true,
                      color: ArenaTheme.success,
                      onTap: () => setState(() => _conclusionVerdicts[idx] = true),
                    ),
                    const SizedBox(width: 4),
                    _verdictPill(
                      label: 'No',
                      selected: picked == false,
                      color: ArenaTheme.error,
                      onTap: () => setState(() => _conclusionVerdicts[idx] = false),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _verdictPill({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? color : ArenaTheme.borderLight),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : ArenaTheme.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SyllogismVennPainter extends CustomPainter {
  final List<String> sets;
  final String relation;
  final double progress;
  final bool highlightSuccess;

  _SyllogismVennPainter({
    required this.sets,
    required this.relation,
    required this.progress,
    required this.highlightSuccess,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s0 = sets.isNotEmpty ? sets[0] : 'A';
    final s1 = sets.length > 1 ? sets[1] : 'B';
    final s2 = sets.length > 2 ? sets[2] : 'C';

    final center = Offset(size.width / 2, size.height / 2);

    if (relation == 'nested') {
      _drawCircle(canvas, center, 64 * progress, const Color(0xFF0D9488), s2, const Offset(0, -48));
      _drawCircle(canvas, center, 44 * progress, const Color(0xFF7C3AED), s1, const Offset(0, -26));
      _drawCircle(canvas, center, 24 * progress, const Color(0xFF2563EB), s0, Offset.zero);
    } else if (relation == 'nested_disjoint') {
      final leftCenter = Offset(size.width * 0.36, size.height * 0.52);
      final rightCenter = Offset(size.width * 0.74, size.height * 0.52);
      _drawCircle(canvas, leftCenter, 54 * progress, const Color(0xFF7C3AED), s1, const Offset(0, -34));
      _drawCircle(canvas, leftCenter, 28 * progress, const Color(0xFF2563EB), s0, Offset.zero);
      _drawCircle(canvas, rightCenter, 40 * progress, const Color(0xFFEA580C), s2, Offset.zero);
    } else {
      final c1 = Offset(size.width * 0.30, size.height * 0.52);
      final c2 = Offset(size.width * 0.48, size.height * 0.52);
      final c3 = Offset(size.width * 0.76, size.height * 0.52);
      _drawCircle(canvas, c1, 44 * progress, const Color(0xFF2563EB), s0, const Offset(-10, 0));
      _drawCircle(canvas, c2, 44 * progress, const Color(0xFF7C3AED), s1, const Offset(10, 0));
      _drawCircle(canvas, c3, 40 * progress, const Color(0xFFEA580C), s2, Offset.zero);
    }
  }

  void _drawCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    String label,
    Offset labelOffset,
  ) {
    if (radius <= 2) return;
    final fill = Paint()
      ..color = color.withOpacity(highlightSuccess ? 0.22 : 0.14)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, fill);
    canvas.drawCircle(center, radius, stroke);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      center + labelOffset - Offset(tp.width / 2, tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _SyllogismVennPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.relation != relation ||
      oldDelegate.highlightSuccess != highlightSuccess;
}
