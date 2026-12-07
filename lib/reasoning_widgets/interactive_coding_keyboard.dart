import 'package:flutter/material.dart';
import 'arena_theme.dart';

class InteractiveCodingKeyboard extends StatefulWidget {
  final String sampleFrom;
  final String sampleTo;
  final String target;
  final String answerWord;
  final ValueChanged<String>? onTypedChanged;

  const InteractiveCodingKeyboard({
    super.key,
    required this.sampleFrom,
    required this.sampleTo,
    required this.target,
    this.answerWord = '',
    this.onTypedChanged,
  });

  @override
  State<InteractiveCodingKeyboard> createState() => _InteractiveCodingKeyboardState();
}

class _InteractiveCodingKeyboardState extends State<InteractiveCodingKeyboard> {
  String _typed = '';
  bool _showNumbers = false;

  @override
  void didUpdateWidget(covariant InteractiveCodingKeyboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _typed = '';
    }
  }

  void _append(String ch) {
    setState(() {
      if (_typed.length < 12) {
        _typed += ch;
        widget.onTypedChanged?.call(_typed);
      }
    });
  }

  void _backspace() {
    if (_typed.isEmpty) return;
    setState(() {
      _typed = _typed.substring(0, _typed.length - 1);
      widget.onTypedChanged?.call(_typed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isNumericMode =
        _showNumbers || RegExp(r'^\d+$').hasMatch(widget.answerWord.trim());
    final keys = isNumericMode
        ? ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']
        : List.generate(26, (i) => String.fromCharCode(65 + i));

    final matched = widget.answerWord.isNotEmpty &&
        _typed.toUpperCase() == widget.answerWord.toUpperCase();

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
              const Icon(Icons.password_rounded, size: 18, color: ArenaTheme.primaryPurple),
              const SizedBox(width: 6),
              const Text(
                'Cipher Pattern & Decoder Pad',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showNumbers = !_showNumbers),
                child: Text(
                  isNumericMode ? 'A-Z Keys' : '0-9 Keys',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ArenaTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '${widget.sampleFrom}  ➜  ${widget.sampleTo}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ArenaTheme.primaryPurple,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Decode: ${widget.target}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ArenaTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: matched ? ArenaTheme.success.withOpacity(0.1) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: matched ? ArenaTheme.success : ArenaTheme.borderLight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _typed.isEmpty ? 'Tap keys to decode...' : _typed,
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w800,
                      color: _typed.isEmpty
                          ? ArenaTheme.textMuted
                          : matched
                              ? ArenaTheme.success
                              : ArenaTheme.textDark,
                    ),
                  ),
                ),
                if (matched)
                  const Icon(Icons.check_circle_rounded, color: ArenaTheme.success, size: 18),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  onPressed: _backspace,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: keys
                .map(
                  (k) => InkWell(
                    onTap: () => _append(k),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: isNumericMode ? 36 : 29,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        k,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ArenaTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
