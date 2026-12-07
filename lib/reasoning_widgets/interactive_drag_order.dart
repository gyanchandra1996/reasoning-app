import 'package:flutter/material.dart';
import 'arena_theme.dart';

/// Interactive Drag-and-Drop scratchpad inside standard topic quizzes
/// (useful for Ranking/Order, Dictionary Order, Word Formation & BODMAS topics).
class InteractiveDragOrderWidget extends StatefulWidget {
  final String title;
  final List<String> items;

  const InteractiveDragOrderWidget({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  State<InteractiveDragOrderWidget> createState() => _InteractiveDragOrderWidgetState();
}

class _InteractiveDragOrderWidgetState extends State<InteractiveDragOrderWidget> {
  late List<String?> _slots;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _slots = List<String?>.filled(widget.items.length, null);
  }

  @override
  void didUpdateWidget(covariant InteractiveDragOrderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items || oldWidget.title != widget.title) {
      _slots = List<String?>.filled(widget.items.length, null);
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.items.where((e) => !_slots.contains(e)).toList();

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
              const Icon(Icons.swap_vert_circle_rounded, size: 18, color: ArenaTheme.primaryPurple),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _slots = List<String?>.filled(widget.items.length, null);
                  _selected = null;
                }),
                child: const Text('Reset'),
              ),
            ],
          ),
          if (remaining.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: remaining.map((item) {
                final active = _selected == item;
                final chip = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? ArenaTheme.primaryPurple : const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ArenaTheme.primaryPurple),
                  ),
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : ArenaTheme.primaryPurple,
                    ),
                  ),
                );
                return Draggable<String>(
                  data: item,
                  feedback: Material(color: Colors.transparent, child: chip),
                  childWhenDragging: Opacity(opacity: 0.35, child: chip),
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = active ? null : item),
                    child: chip,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_slots.length, (i) {
              final val = _slots[i];
              return DragTarget<String>(
                onAcceptWithDetails: (details) {
                  setState(() {
                    final oldIdx = _slots.indexOf(details.data);
                    final displaced = _slots[i];
                    if (oldIdx != -1) _slots[oldIdx] = displaced;
                    _slots[i] = details.data;
                    _selected = null;
                  });
                },
                builder: (context, candidate, _) {
                  final hovering = candidate.isNotEmpty;
                  return GestureDetector(
                    onTap: () {
                      if (_selected != null) {
                        setState(() {
                          final oldIdx = _slots.indexOf(_selected);
                          final displaced = _slots[i];
                          if (oldIdx != -1) _slots[oldIdx] = displaced;
                          _slots[i] = _selected;
                          _selected = null;
                        });
                      } else if (val != null) {
                        setState(() => _slots[i] = null);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: val != null
                            ? ArenaTheme.primaryBlue.withOpacity(0.1)
                            : (hovering
                                ? ArenaTheme.primaryPurple.withOpacity(0.15)
                                : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: val != null || hovering
                              ? ArenaTheme.primaryBlue
                              : ArenaTheme.borderLight,
                        ),
                      ),
                      child: Text(
                        val != null ? '${i + 1}. $val' : 'Slot ${i + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: val != null ? FontWeight.w800 : FontWeight.w600,
                          color: val != null ? ArenaTheme.primaryBlue : ArenaTheme.textMuted,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
