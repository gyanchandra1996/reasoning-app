import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 9 Mathematical Reasoning topics (180 total).
class MathematicalBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_missingNumber());
    list.addAll(_numberPuzzles());
    list.addAll(_mathSeries());
    list.addAll(_operatorReplacement());
    list.addAll(_equationBalancing());
    list.addAll(_arithmeticReasoning());
    list.addAll(_numberMatrix());
    list.addAll(_magicSquare());
    list.addAll(_mathSymbols());
    return list;
  }

  static List<ReasoningQuestion> _missingNumber() {
    return List.generate(20, (i) {
      final k = i + 2;
      final s1 = k, s2 = k + 2, s3 = k + 4, s4 = k + 6;
      final ans = s4 * s4;
      return ReasoningQuestion(
        id: 'm_mn_${i + 1}',
        topicId: 'missing_number',
        subtopic: 'Square Circle Pair #${i + 1}',
        question: 'Opposite circle pairs: ($s1 → ${s1 * s1}), ($s2 → ${s2 * s2}), ($s3 → ${s3 * s3}), ($s4 → ?). Find ?.',
        questionHi: 'वृत्त के विपरीत खंडों में जोड़े हैं: ($s1 → ${s1 * s1}), ($s2 → ${s2 * s2}), ($s3 → ${s3 * s3}), ($s4 → ?)। ? ज्ञात करें।',
        options: ['${ans - 10}', '$ans', '${ans + 8}', '${s4 * 2}'],
        optionsHi: ['${ans - 10}', '$ans', '${ans + 8}', '${s4 * 2}'],
        correctIndex: 1,
        explanation: 'Each opposite segment equals n²: $s4² = $ans.',
        explanationHi: 'प्रत्येक विपरीत संख्या n² है: $s4² = $ans।',
        shortcutTrick: 'Check opposite pairs in radial puzzles for squares/cubes.',
        shortcutTrickHi: 'विपरीत जोड़ों में वर्ग या घन की जाँच करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Square $s4.',
        hintHi: '$s4 का वर्ग करें।',
        figureSpec: {
          'type': 'number_series',
          'blocks': ['$s1→${s1 * s1}', '$s2→${s2 * s2}', '$s3→${s3 * s3}', '$s4→?'],
          'diffs': ['n²', 'n²', 'n²', 'n²'],
        },
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _numberPuzzles() {
    return List.generate(20, (i) {
      final a1 = 2 + (i % 4), b1 = 3 + (i % 5);
      final a2 = 4 + (i % 3), b2 = 5 + (i % 4);
      final a3 = 6 + (i % 5), b3 = 3 + (i % 6);
      final k = (i % 3) + 1;
      final c1 = a1 * b1 + k;
      final c2 = a2 * b2 + k;
      final ans = a3 * b3 + k;
      return ReasoningQuestion(
        id: 'm_np_${i + 1}',
        topicId: 'number_puzzles',
        subtopic: 'Column Product + $k',
        question: 'Column rule: ($a1, $b1 → $c1), ($a2, $b2 → $c2), ($a3, $b3 → ?). Find ?.',
        questionHi: 'स्तंभ नियम: ($a1, $b1 → $c1), ($a2, $b2 → $c2), ($a3, $b3 → ?)। ? ज्ञात करें।',
        options: ['${ans - 2}', '$ans', '${ans + 3}', '${ans + 5}'],
        optionsHi: ['${ans - 2}', '$ans', '${ans + 3}', '${ans + 5}'],
        correctIndex: 1,
        explanation: 'Bottom value = (Top × Middle) + $k => ($a3 × $b3) + $k = $ans.',
        explanationHi: 'निचली संख्या = (ऊपर × मध्य) + $k = $ans।',
        shortcutTrick: 'Test product + constant when bottom row grows fast.',
        shortcutTrickHi: 'बड़ी संख्या के लिए गुणन + नियतांक जाँचें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Multiply $a3 × $b3 and add $k.',
        hintHi: '$a3 × $b3 में $k जोड़ें।',
        figureSpec: {
          'type': 'matrix',
          'rows': [
            ['$a1', '$a2', '$a3'],
            ['$b1', '$b2', '$b3'],
            ['$c1', '$c2', '?'],
          ],
        },
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _mathSeries() {
    const primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97];
    return List.generate(20, (i) {
      if (i % 2 == 0) {
        final start = i ~/ 2;
        final sub = primes.sublist(start, start + 5);
        final ans = primes[start + 5];
        return ReasoningQuestion(
          id: 'm_ms_${i + 1}',
          topicId: 'mathematical_series',
          subtopic: 'Prime Sequence #${i + 1}',
          question: 'Find the next prime in the series: ${sub.join(', ')}, ?',
          questionHi: 'अभाज्य संख्या श्रृंखला का अगला पद ज्ञात करें: ${sub.join(', ')}, ?',
          options: ['${ans - 2}', '$ans', '${ans + 2}', '${ans + 4}'],
          optionsHi: ['${ans - 2}', '$ans', '${ans + 2}', '${ans + 4}'],
          correctIndex: 1,
          explanation: 'Consecutive prime numbers after ${sub.last} is $ans.',
          explanationHi: '${sub.last} के बाद अगली अभाज्य संख्या $ans है।',
          shortcutTrick: 'Eliminate multiples of 2, 3, 5, 7 to spot the next prime.',
          shortcutTrickHi: '2, 3, 5, 7 के गुणज हटाकर अगली अभाज्य संख्या पहचानें।',
          difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
          hint: 'Next prime after ${sub.last}.',
          hintHi: '${sub.last} के बाद अगली अभाज्य संख्या।',
          figureSpec: {
            'type': 'number_series',
            'blocks': [...sub.map((e) => '$e'), '?'],
            'diffs': const ['prime', 'prime', 'prime', 'prime', 'prime'],
          },
          examCategory: 'SSC',
        );
      } else {
        // n² - 1 series
        final start = (i ~/ 2) + 2;
        final terms = List.generate(5, (j) => (start + j) * (start + j) - 1);
        final ans = (start + 5) * (start + 5) - 1;
        return ReasoningQuestion(
          id: 'm_ms_${i + 1}',
          topicId: 'mathematical_series',
          subtopic: 'n² - 1 Series',
          question: 'Complete the series: ${terms.join(', ')}, ?',
          questionHi: 'श्रृंखला पूर्ण करें: ${terms.join(', ')}, ?',
          options: ['${ans - 3}', '$ans', '${ans + 2}', '${ans + 6}'],
          optionsHi: ['${ans - 3}', '$ans', '${ans + 2}', '${ans + 6}'],
          correctIndex: 1,
          explanation: 'Terms follow n² - 1 for n = $start..${start + 5}. Next = ${start + 5}² - 1 = $ans.',
          explanationHi: 'नियम n² - 1 के अनुसार अगला पद = $ans।',
          shortcutTrick: 'Add +1 to every term to recognize perfect squares instantly.',
          shortcutTrickHi: 'हर पद में +1 जोड़ते ही पूर्ण वर्ग दिख जाएँगे।',
          difficulty: DifficultyLevel.medium,
          hint: 'Every term is 1 less than a square.',
          hintHi: 'हर संख्या एक पूर्ण वर्ग से 1 कम है।',
          figureSpec: {
            'type': 'number_series',
            'blocks': [...terms.map((e) => '$e'), '?'],
            'diffs': const ['n²-1', 'n²-1', 'n²-1', 'n²-1', 'n²-1'],
          },
          examCategory: 'Banking',
        );
      }
    });
  }

  static List<ReasoningQuestion> _operatorReplacement() {
    return List.generate(20, (i) {
      final q = (i % 5) + 2; // quotient
      final div = (i % 4) + 2;
      final num1 = q * div;
      final m1 = (i % 3) + 2;
      final m2 = (i % 4) + 3;
      final sub = (i % 5) + 1;
      final rhs = q + m1 * m2 - sub;
      // Original writes + and ÷ swapped: num1 + div ÷ m1 × m2 - sub = rhs
      return ReasoningQuestion(
        id: 'm_or_${i + 1}',
        topicId: 'operator_replacement',
        subtopic: 'Swap Two Signs #${i + 1}',
        question: 'Which two signs must be interchanged to make $num1 + $div ÷ $m1 × $m2 - $sub = $rhs true?',
        questionHi: '$num1 + $div ÷ $m1 × $m2 - $sub = $rhs को सही बनाने के लिए किन दो चिह्नों को बदलें?',
        options: const ['+ and ÷', '+ and -', '÷ and ×', '- and ×'],
        optionsHi: const ['+ और ÷', '+ और -', '÷ और ×', '- और ×'],
        correctIndex: 0,
        explanation: 'Swapping + and ÷ gives: $num1 ÷ $div + $m1 × $m2 - $sub = $q + ${m1 * m2} - $sub = $rhs.',
        explanationHi: '+ और ÷ बदलने पर: $num1 ÷ $div + $m1 × $m2 - $sub = $rhs।',
        shortcutTrick: 'Move ÷ where it produces an exact integer ($num1 ÷ $div = $q).',
        shortcutTrickHi: '÷ को वहाँ रखें जहाँ पूरा भाग जाए ($num1 ÷ $div = $q)।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: '$num1 ÷ $div gives an exact whole number.',
        hintHi: '$num1 ÷ $div से पूर्णांक मिलता है।',
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _equationBalancing() {
    return List.generate(20, (i) {
      final q = (i % 6) + 3;
      final d = (i % 4) + 2;
      final n = q * d;
      final mult = (i % 5) + 2;
      final add = (i % 7) + 1;
      final rhs = q * mult + add;
      return ReasoningQuestion(
        id: 'm_eb_${i + 1}',
        topicId: 'equation_balancing',
        subtopic: 'Fill Operators #${i + 1}',
        question: 'Replace * signs to balance: $n * $d * $mult * $add = $rhs',
        questionHi: 'समीकरण संतुलित करने हेतु * के स्थान पर चिह्न चुनें: $n * $d * $mult * $add = $rhs',
        options: const ['÷, ×, +', '+, ×, -', '÷, +, ×', '×, -, ÷'],
        optionsHi: const ['÷, ×, +', '+, ×, -', '÷, +, ×', '×, -, ÷'],
        correctIndex: 0,
        explanation: '$n ÷ $d × $mult + $add = $q × $mult + $add = $rhs.',
        explanationHi: '$n ÷ $d × $mult + $add = $rhs।',
        shortcutTrick: 'Start by testing ÷ at the first divisible pair ($n ÷ $d).',
        shortcutTrickHi: 'पहले विभाज्य जोड़े ($n ÷ $d) से शुरुआत करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Try ÷ as the first sign.',
        hintHi: 'पहला चिह्न ÷ रखकर देखें।',
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _arithmeticReasoning() {
    return List.generate(20, (i) {
      final cows = 10 + i;
      final hens = 12 + (i % 7);
      final heads = cows + hens;
      final legs = cows * 4 + hens * 2;
      return ReasoningQuestion(
        id: 'm_ar_${i + 1}',
        topicId: 'arithmetic_reasoning',
        subtopic: 'Heads & Legs #${i + 1}',
        question: 'A farm has cows and hens with $heads heads and $legs legs. How many cows are there?',
        questionHi: 'एक फार्म में गायें और मुर्गियाँ हैं जिनके कुल $heads सिर और $legs पैर हैं। गायों की संख्या बताएँ।',
        options: ['${cows - 2}', '$cows', '${cows + 3}', '${cows + 6}'],
        optionsHi: ['${cows - 2}', '$cows', '${cows + 3}', '${cows + 6}'],
        correctIndex: 1,
        explanation: 'Cows = (Legs ÷ 2) - Heads = ${legs ~/ 2} - $heads = $cows.',
        explanationHi: 'गायें = ($legs ÷ 2) - $heads = $cows।',
        shortcutTrick: '4-legged count = (Total Legs ÷ 2) - Total Heads!',
        shortcutTrickHi: '4 पैर वाले = (कुल पैर ÷ 2) - कुल सिर!',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Take half of $legs and subtract $heads.',
        hintHi: '$legs का आधा करके $heads घटाएँ।',
        examCategory: 'Police',
      );
    });
  }

  static List<ReasoningQuestion> _numberMatrix() {
    return List.generate(20, (i) {
      final r1a = 2 + (i % 3), r1b = 3 + (i % 4);
      final r2a = 4 + (i % 3), r2b = 5 + (i % 4);
      final r3a = 6 + (i % 5), r3b = 4 + (i % 6);
      final r1c = r1a * r1b;
      final r2c = r2a * r2b;
      final ans = r3a * r3b;
      return ReasoningQuestion(
        id: 'm_mat_${i + 1}',
        topicId: 'number_matrix',
        subtopic: 'Row Product Matrix #${i + 1}',
        question: 'Find the missing value in the 3×3 matrix.',
        questionHi: '3×3 संख्या मैट्रिक्स में लुप्त संख्या ज्ञात करें।',
        options: ['${ans - 4}', '$ans', '${ans + 4}', '${ans + 8}'],
        optionsHi: ['${ans - 4}', '$ans', '${ans + 4}', '${ans + 8}'],
        correctIndex: 1,
        explanation: 'Col 1 × Col 2 = Col 3 => $r3a × $r3b = $ans.',
        explanationHi: 'स्तंभ 1 × स्तंभ 2 = स्तंभ 3 => $r3a × $r3b = $ans।',
        shortcutTrick: 'Check Row 1 product/sum first.',
        shortcutTrickHi: 'पहले पहली पंक्ति के गुणन/योग की जाँच करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Multiply $r3a and $r3b.',
        hintHi: '$r3a और $r3b का गुणा करें।',
        figureSpec: {
          'type': 'matrix',
          'rows': [
            ['$r1a', '$r1b', '$r1c'],
            ['$r2a', '$r2b', '$r2c'],
            ['$r3a', '$r3b', '?'],
          ],
        },
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _magicSquare() {
    return List.generate(20, (i) {
      final k = (i % 5) + 1;
      final base = [
        [8 * k, 1 * k, 6 * k],
        [3 * k, 5 * k, 7 * k],
        [4 * k, 9 * k, 2 * k],
      ];
      final row = (i ~/ 3) % 3;
      final col = i % 3;
      final ans = base[row][col];
      final sum = 15 * k;
      final display = List.generate(
        3,
        (r) => List.generate(3, (c) => (r == row && c == col) ? '?' : '${base[r][c]}'),
      );
      return ReasoningQuestion(
        id: 'm_mag_${i + 1}',
        topicId: 'magic_square',
        subtopic: 'Magic Sum $sum',
        question: 'Every row, column & diagonal sums to $sum. Find ?.',
        questionHi: 'प्रत्येक पंक्ति, स्तंभ व विकर्ण का योग $sum है। ? ज्ञात करें।',
        options: ['${ans - k}', '$ans', '${ans + k}', '${ans + 2 * k}'],
        optionsHi: ['${ans - k}', '$ans', '${ans + k}', '${ans + 2 * k}'],
        correctIndex: 1,
        explanation: 'Row/Column sum = $sum, giving ? = $ans.',
        explanationHi: 'पंक्ति का कुल योग $sum है, अतः ? = $ans।',
        shortcutTrick: 'Subtract the two known values in the ? row from $sum.',
        shortcutTrickHi: '$sum में से उस पंक्ति की अन्य दो संख्याएँ घटाएँ।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Row total must equal $sum.',
        hintHi: 'पंक्ति का योग $sum होना चाहिए।',
        figureSpec: {'type': 'matrix', 'rows': display},
        examCategory: 'CTET',
      );
    });
  }

  static List<ReasoningQuestion> _mathSymbols() {
    const vars = [
      ['P', 'Q', 'R', 'S'],
      ['A', 'B', 'C', 'D'],
      ['K', 'L', 'M', 'N'],
      ['W', 'X', 'Y', 'Z'],
    ];
    return List.generate(20, (i) {
      final v = vars[i % vars.length];
      final a = v[0], b = v[1], c = v[2], d = v[3];
      return ReasoningQuestion(
        id: 'm_sym_${i + 1}',
        topicId: 'mathematical_symbols',
        subtopic: 'Coded Inequality #${i + 1}',
        question: 'If $a > $b = $c >= $d, which conclusion is definitely TRUE?',
        questionHi: 'यदि $a > $b = $c >= $d हो, तो कौन-सा निष्कर्ष निश्चित रूप से सत्य है?',
        options: ['$a > $d', '$d > $b', '$a = $c', '$c > $a'],
        optionsHi: ['$a > $d', '$d > $b', '$a = $c', '$c > $a'],
        correctIndex: 0,
        explanation: '$a > $b = $c >= $d strictly establishes $a > $d.',
        explanationHi: '$a > $b = $c >= $d से निश्चित रूप से $a > $d सिद्ध होता है।',
        shortcutTrick: 'Priority order along same-direction signs: > dominates >= and =.',
        shortcutTrickHi: 'एक दिशा के चिह्नों में > सबसे प्रबल होता है।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Follow signs from $a to $d.',
        hintHi: '$a से $d तक चिह्न देखें।',
        examCategory: 'Banking',
      );
    });
  }
}
