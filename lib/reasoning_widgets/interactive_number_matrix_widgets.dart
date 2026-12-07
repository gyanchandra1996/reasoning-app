import 'package:flutter/material.dart';
import 'arena_theme.dart';

class NumberSeriesBlocksWidget extends StatelessWidget {
  final List<String> blocks;
  final List<String> diffs;
  final bool showPatternHints;

  const NumberSeriesBlocksWidget({
    super.key,
    required this.blocks,
    required this.diffs,
    this.showPatternHints = false,
  });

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
              Icon(Icons.linear_scale_rounded, size: 18, color: ArenaTheme.primaryBlue),
              SizedBox(width: 6),
              Text(
                'Number Block Sequence',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(blocks.length, (i) {
                final isMissing = blocks[i].contains('?');
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: isMissing
                            ? const LinearGradient(
                                colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                              )
                            : null,
                        color: isMissing ? null : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isMissing ? Colors.transparent : const Color(0xFFBFDBFE),
                        ),
                      ),
                      child: Text(
                        blocks[i],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isMissing ? Colors.white : ArenaTheme.textDark,
                        ),
                      ),
                    ),
                    if (i < blocks.length - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showPatternHints && i < diffs.length)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ArenaTheme.accentOrange.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  diffs[i],
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: ArenaTheme.accentOrange,
                                  ),
                                ),
                              ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: ArenaTheme.textMuted,
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class MatrixGridPuzzleWidget extends StatelessWidget {
  final List<List<String>> rows;

  const MatrixGridPuzzleWidget({super.key, required this.rows});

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
              Icon(Icons.grid_on_rounded, size: 18, color: ArenaTheme.accentTeal),
              SizedBox(width: 6),
              Text(
                'Reasoning Matrix Board',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Column(
            children: rows.map((row) {
              return Row(
                children: row.map((cell) {
                  final isMissing = cell.contains('?');
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: isMissing
                            ? const LinearGradient(
                                colors: [Color(0xFFEA580C), Color(0xFFD97706)],
                              )
                            : null,
                        color: isMissing ? null : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isMissing ? Colors.transparent : ArenaTheme.borderLight,
                        ),
                      ),
                      child: Text(
                        cell,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isMissing ? Colors.white : ArenaTheme.textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
