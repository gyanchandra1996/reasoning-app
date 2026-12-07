import 'dart:math';
import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveSeatingArena extends StatefulWidget {
  final String layout; // 'circular' or 'linear'
  final List<String> people;
  final List<String> clues;
  final List<String> correctArrangement;

  const InteractiveSeatingArena({
    super.key,
    required this.layout,
    required this.people,
    required this.clues,
    required this.correctArrangement,
  });

  @override
  State<InteractiveSeatingArena> createState() => _InteractiveSeatingArenaState();
}

class _InteractiveSeatingArenaState extends State<InteractiveSeatingArena> {
  late List<String?> _seats;
  int _revealedClues = 1;
  String? _selectedPerson;
  String? _statusMsg;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _seats = List<String?>.filled(widget.people.length, null);
  }

  @override
  void didUpdateWidget(covariant InteractiveSeatingArena oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.people != widget.people) {
      _seats = List<String?>.filled(widget.people.length, null);
      _revealedClues = 1;
      _selectedPerson = null;
      _statusMsg = null;
      _isCorrect = false;
    }
  }

  List<String> get _unplacedPeople =>
      widget.people.where((p) => !_seats.contains(p)).toList();

  void _assignToSeat(int seatIdx, String person) {
    setState(() {
      for (int i = 0; i < _seats.length; i++) {
        if (_seats[i] == person) _seats[i] = null;
      }
      _seats[seatIdx] = person;
      _selectedPerson = null;
      _statusMsg = null;
    });
  }

  void _validateArrangement() {
    if (_seats.any((s) => s == null)) {
      setState(() {
        _isCorrect = false;
        _statusMsg = 'Place all characters in seats first!';
      });
      return;
    }
    final placed = _seats.map((e) => e!).toList();
    bool match = true;
    if (widget.layout == 'circular') {
      // Any circular rotation matching relative order is valid
      match = false;
      final n = widget.correctArrangement.length;
      for (int offset = 0; offset < n; offset++) {
        bool ok = true;
        for (int i = 0; i < n; i++) {
          if (placed[i] != widget.correctArrangement[(i + offset) % n]) {
            ok = false;
            break;
          }
        }
        if (ok) {
          match = true;
          break;
        }
      }
    } else {
      for (int i = 0; i < placed.length && i < widget.correctArrangement.length; i++) {
        if (placed[i] != widget.correctArrangement[i]) {
          match = false;
          break;
        }
      }
    }

    setState(() {
      _isCorrect = match;
      _statusMsg = match
          ? 'Exact arrangement verified! Now pick the matching answer below.'
          : 'Arrangement does not satisfy all clues yet. Try swapping seats!';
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.event_seat_rounded, size: 18, color: ArenaTheme.accentTeal),
              const SizedBox(width: 6),
              Text(
                widget.layout == 'circular'
                    ? 'Circular Table Builder'
                    : 'Linear / Stack Seat Builder',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _seats = List<String?>.filled(widget.people.length, null);
                    _statusMsg = null;
                    _isCorrect = false;
                  });
                },
                child: const Text('Clear'),
              ),
            ],
          ),
          // Clue stepper
          if (widget.clues.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF99F6E4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Clues ($_revealedClues/${widget.clues.length})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: ArenaTheme.accentTeal,
                        ),
                      ),
                      const Spacer(),
                      if (_revealedClues < widget.clues.length)
                        GestureDetector(
                          onTap: () => setState(() => _revealedClues++),
                          child: const Text(
                            '+ Next Clue',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: ArenaTheme.primaryBlue,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ...widget.clues.take(_revealedClues).toList().asMap().entries.map(
                        (e) => Text(
                          '• ${e.value}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          // Draggable / tappable character tray
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _unplacedPeople.map((person) {
              final selected = _selectedPerson == person;
              return Draggable<String>(
                data: person,
                feedback: Material(
                  color: Colors.transparent,
                  child: _characterChip(person, true),
                ),
                childWhenDragging: Opacity(opacity: 0.35, child: _characterChip(person, false)),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPerson = selected ? null : person),
                  child: _characterChip(person, selected),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          // Seating table
          if (widget.layout == 'circular')
            _buildCircularTable()
          else
            _buildLinearSeats(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _validateArrangement,
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                  label: const Text('Check Arrangement'),
                ),
              ),
            ],
          ),
          if (_statusMsg != null) ...[
            const SizedBox(height: 6),
            Text(
              _statusMsg!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _isCorrect ? ArenaTheme.success : ArenaTheme.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _characterChip(String name, bool highlighted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted ? ArenaTheme.primaryBlue : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ArenaTheme.primaryBlue),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: highlighted ? Colors.white : ArenaTheme.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildCircularTable() {
    final n = _seats.length;
    return SizedBox(
      height: 195,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cx = constraints.maxWidth / 2;
          const cy = 96.0;
          const radius = 66.0;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF1F5F9),
                  border: Border.all(color: ArenaTheme.borderLight, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Table',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ArenaTheme.textMuted,
                  ),
                ),
              ),
              ...List.generate(n, (i) {
                final angle = -pi / 2 + (2 * pi * i / n);
                final x = cx + radius * cos(angle) - 24;
                final y = cy + radius * sin(angle) - 24;
                return Positioned(
                  left: x,
                  top: y,
                  child: _seatSlot(i, 'S${i + 1}'),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLinearSeats() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(
        _seats.length,
        (i) => _seatSlot(i, 'Pos ${i + 1}'),
      ),
    );
  }

  Widget _seatSlot(int index, String label) {
    final occupant = _seats[index];
    return DragTarget<String>(
      onAcceptWithDetails: (details) => _assignToSeat(index, details.data),
      builder: (context, candidate, _) {
        final hovering = candidate.isNotEmpty;
        return GestureDetector(
          onTap: () {
            if (_selectedPerson != null) {
              _assignToSeat(index, _selectedPerson!);
            } else if (occupant != null) {
              setState(() => _seats[index] = null);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: occupant != null
                  ? ArenaTheme.accentTeal
                  : hovering
                      ? ArenaTheme.primaryBlue.withOpacity(0.18)
                      : Colors.white,
              border: Border.all(
                color: occupant != null ? ArenaTheme.accentTeal : ArenaTheme.primaryBlue,
                width: 1.8,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              occupant ?? label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: occupant != null ? 11.5 : 10,
                fontWeight: FontWeight.w800,
                color: occupant != null ? Colors.white : ArenaTheme.textMuted,
              ),
            ),
          ),
        );
      },
    );
  }
}
