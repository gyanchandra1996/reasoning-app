import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveFamilyTreeWidget extends StatefulWidget {
  final List<String> nodes;
  final List<String> links;
  final String targetRole;

  const InteractiveFamilyTreeWidget({
    super.key,
    required this.nodes,
    required this.links,
    required this.targetRole,
  });

  @override
  State<InteractiveFamilyTreeWidget> createState() => _InteractiveFamilyTreeWidgetState();
}

class _InteractiveFamilyTreeWidgetState extends State<InteractiveFamilyTreeWidget> {
  final Map<int, String> _slotTags = {};
  static const List<String> _roleTags = ['Father', 'Mother', 'Aunt', 'Cousin', 'Grandma', 'Child'];
  String? _activeTag;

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
          const Row(
            children: [
              Icon(Icons.account_tree_rounded, size: 18, color: ArenaTheme.primaryPurple),
              SizedBox(width: 6),
              Text(
                'Family Tree Builder (Tap tag -> Tap node)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _roleTags.map((tag) {
              final selected = _activeTag == tag;
              return GestureDetector(
                onTap: () => setState(() => _activeTag = selected ? null : tag),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: selected ? ArenaTheme.primaryPurple : const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ArenaTheme.primaryPurple.withOpacity(0.5)),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : ArenaTheme.primaryPurple,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ArenaTheme.borderLight),
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: widget.nodes.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final custom = _slotTags[idx];
                    return GestureDetector(
                      onTap: () {
                        if (_activeTag != null) {
                          setState(() {
                            _slotTags[idx] = _activeTag!;
                            _activeTag = null;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: custom != null
                              ? ArenaTheme.primaryBlue.withOpacity(0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: custom != null ? ArenaTheme.primaryBlue : ArenaTheme.borderLight,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              entry.value,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            if (custom != null)
                              Text(
                                'Tag: $custom',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: ArenaTheme.primaryBlue,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (widget.links.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: widget.links
                        .map((l) => Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(l, style: const TextStyle(fontSize: 11)),
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
