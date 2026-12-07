import 'dart:math';
import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveVennBuilder extends StatefulWidget {
  final List<String> sets;
  final String expectedMode;

  const InteractiveVennBuilder({
    super.key,
    required this.sets,
    required this.expectedMode,
  });

  @override
  State<InteractiveVennBuilder> createState() => _InteractiveVennBuilderState();
}

class _InteractiveVennBuilderState extends State<InteractiveVennBuilder> {
  late List<Offset> _positions;
  final List<double> _radii = [56, 32, 44];
  String _feedback = 'Drag circles to model the relationship!';
  bool _isMatch = false;

  @override
  void initState() {
    super.initState();
    _resetPositions();
  }

  void _resetPositions() {
    _positions = [
      const Offset(75, 95),
      const Offset(165, 95),
      const Offset(255, 95),
    ];
    _evaluateGeometry();
  }

  void _evaluateGeometry() {
    final d01 = (_positions[0] - _positions[1]).distance;
    final d02 = (_positions[0] - _positions[2]).distance;
    final d12 = (_positions[1] - _positions[2]).distance;

    final c1Inside0 = d01 + _radii[1] <= _radii[0] + 8;
    final overlaps2 = d02 < (_radii[0] + _radii[2] - 8) && d12 < (_radii[1] + _radii[2] + 24);

    if (widget.expectedMode == 'subset_overlap') {
      if (c1Inside0 && overlaps2) {
        _isMatch = true;
        _feedback = 'Great! ${widget.sets.length > 1 ? widget.sets[1] : "Inner"} is inside ${widget.sets[0]} and overlaps ${widget.sets.length > 2 ? widget.sets[2] : "Set 3"}.';
      } else if (c1Inside0) {
        _isMatch = false;
        _feedback = 'Almost! Overlap ${widget.sets.length > 2 ? widget.sets[2] : "the 3rd circle"} across the boundary.';
      } else {
        _isMatch = false;
        _feedback = 'Tip: Place ${widget.sets.length > 1 ? widget.sets[1] : "Circle 2"} inside ${widget.sets[0]} first.';
      }
    } else {
      _isMatch = true;
      _feedback = 'Detected overlapping Venn model.';
    }
  }

  @override
  Widget build(BuildContext context) {
    const colors = [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFF0D9488)];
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
              const Icon(Icons.bubble_chart_rounded, size: 18, color: ArenaTheme.accentTeal),
              const SizedBox(width: 6),
              const Text(
                'Interactive Venn Sandbox (Drag Circles)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                tooltip: 'Reset circles',
                onPressed: () => setState(_resetPositions),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              const h = 190.0;
              return Container(
                height: h,
                width: w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isMatch ? ArenaTheme.success : ArenaTheme.borderLight,
                    width: _isMatch ? 1.8 : 1,
                  ),
                ),
                child: Stack(
                  children: List.generate(min(3, widget.sets.length), (i) {
                    final r = _radii[i];
                    final pos = _positions[i];
                    return Positioned(
                      left: (pos.dx - r).clamp(0, w - r * 2),
                      top: (pos.dy - r).clamp(0, h - r * 2),
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            final nx = (pos.dx + details.delta.dx).clamp(r, w - r);
                            final ny = (pos.dy + details.delta.dy).clamp(r, h - r);
                            _positions[i] = Offset(nx, ny);
                            _evaluateGeometry();
                          });
                        },
                        child: Container(
                          width: r * 2,
                          height: r * 2,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors[i].withOpacity(0.18),
                            border: Border.all(color: colors[i], width: 2.2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.sets[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: colors[i],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: _isMatch
                  ? ArenaTheme.success.withOpacity(0.1)
                  : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _feedback,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _isMatch ? ArenaTheme.success : ArenaTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
