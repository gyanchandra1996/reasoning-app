import 'dart:math';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import 'banks/advanced_bank.dart';
import 'banks/analytical_bank.dart';
import 'banks/logical_bank.dart';
import 'banks/mathematical_bank.dart';
import 'banks/nonverbal_bank.dart';
import 'banks/verbal_bank.dart';

class ReasoningQuestionBank {
  static final List<ReasoningQuestion> _cachedBuiltIn = [
    ...VerbalBank.build(),
    ...LogicalBank.build(),
    ...AnalyticalBank.build(),
    ...NonVerbalBank.build(),
    ...MathematicalBank.build(),
    ...AdvancedBank.build(),
  ];

  static List<ReasoningQuestion> get builtInQuestions => _cachedBuiltIn;

  /// Builds a rich session question list combining DB/imported questions for [topicId]
  /// with procedural competitive-exam puzzles so every mode gets [targetCount] questions.
  static List<ReasoningQuestion> buildSessionQuestions({
    required String topicId,
    required List<ReasoningQuestion> availableDbQuestions,
    required int targetCount,
    DifficultyLevel? difficultyFilter,
    int seed = 42,
  }) {
    final topicPool = availableDbQuestions.where((q) => q.topicId == topicId).toList();
    final filtered = difficultyFilter == null
        ? List<ReasoningQuestion>.from(topicPool)
        : topicPool.where((q) => q.difficulty == difficultyFilter).toList();

    final baseList = filtered.isNotEmpty ? filtered : List<ReasoningQuestion>.from(topicPool);
    final rng = Random(seed);
    baseList.shuffle(rng);

    final result = <ReasoningQuestion>[...baseList.take(targetCount)];
    int genIndex = 0;
    while (result.length < targetCount) {
      final generated = _generateProceduralQuestion(
        topicId: topicId,
        difficulty: difficultyFilter ?? DifficultyLevel.values[genIndex % 3],
        seed: seed + genIndex * 37 + result.length * 13,
        serial: genIndex + 1,
      );
      if (generated != null) {
        result.add(generated);
      } else {
        // Pull complementary questions from same category so sessions never run short
        final topic = ReasoningTopicsCatalog.findById(topicId);
        final sameCategory = topic == null
            ? availableDbQuestions
            : availableDbQuestions.where((q) {
                final qt = ReasoningTopicsCatalog.findById(q.topicId);
                return qt?.category == topic.category;
              }).toList();
        if (sameCategory.isNotEmpty) {
          final pick = sameCategory[(seed + genIndex) % sameCategory.length];
          if (!result.any((r) => r.id == pick.id)) {
            result.add(pick);
          } else {
            break;
          }
        } else {
          break;
        }
      }
      genIndex++;
      if (genIndex > targetCount * 3) break;
    }
    return result;
  }

  static ReasoningQuestion? _generateProceduralQuestion({
    required String topicId,
    required DifficultyLevel difficulty,
    required int seed,
    required int serial,
  }) {
    final rng = Random(seed);
    switch (topicId) {
      case 'number_series':
      case 'mathematical_series':
        return _genNumberSeries(topicId, difficulty, rng, serial);
      case 'coding_decoding':
      case 'alphabet_series':
      case 'alphabet_test':
        return _genCodingQuestion(topicId, difficulty, rng, serial);
      case 'direction_distance':
        return _genDirectionQuestion(difficulty, rng, serial);
      case 'clock':
        return _genClockQuestion(difficulty, rng, serial);
      case 'calendar':
        return _genCalendarQuestion(difficulty, rng, serial);
      case 'mirror_images':
        return _genMirrorClockQuestion(difficulty, rng, serial);
      case 'missing_number':
      case 'number_matrix':
      case 'number_puzzles':
        return _genMatrixQuestion(topicId, difficulty, rng, serial);
      case 'magic_square':
        return _genMagicSquareQuestion(difficulty, rng, serial);
      case 'mathematical_operations':
      case 'equation_balancing':
      case 'arithmetic_reasoning':
        return _genArithmeticQuestion(topicId, difficulty, rng, serial);
      case 'ranking_order':
        return _genRankingQuestion(difficulty, rng, serial);
      case 'counting_triangles':
      case 'counting_squares':
        return _genCountingQuestion(topicId, difficulty, rng, serial);
      case 'cube_dice':
      case 'dice_rotation':
        return _genDiceQuestion(topicId, difficulty, rng, serial);
      default:
        return null;
    }
  }

  static ReasoningQuestion _genNumberSeries(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final start = rng.nextInt(9) + 2;
    final step = rng.nextInt(5) + 2;
    final mult = diff == DifficultyLevel.easy ? 1 : 2;
    final terms = <int>[start];
    final diffs = <String>[];
    for (int i = 1; i <= 5; i++) {
      final prev = terms.last;
      final next = mult == 1 ? prev + step * i : prev * 2 + step;
      diffs.add(mult == 1 ? '+${step * i}' : '×2+$step');
      terms.add(next);
    }
    final answer = terms.last;
    final opts = _uniqueOptions(answer, rng, step: 4);
    return ReasoningQuestion(
      id: 'gen_${topicId}_$serial',
      topicId: topicId,
      subtopic: mult == 1 ? 'Progressive Gap' : 'Multiply & Add',
      question: 'Find the missing number: ${terms.sublist(0, 5).join(', ')}, ?',
      questionHi: 'लुप्त संख्या ज्ञात करें: ${terms.sublist(0, 5).join(', ')}, ?',
      options: opts.map((e) => '$e').toList(),
      optionsHi: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(answer),
      explanation: mult == 1
          ? 'Differences grow by +$step each step (${diffs.join(', ')}). Next = $answer.'
          : 'Each term follows (previous × 2 + $step). Next = $answer.',
      explanationHi: mult == 1
          ? 'प्रत्येक चरण में अंतर +$step बढ़ता है। उत्तर = $answer।'
          : 'प्रत्येक पद = (पिछला × 2 + $step)। उत्तर = $answer।',
      shortcutTrick: 'Write differences between consecutive terms immediately.',
      shortcutTrickHi: 'क्रमिक पदों के बीच का अंतर तुरंत लिखें।',
      difficulty: diff,
      hint: mult == 1 ? 'Difference increases by +$step.' : 'Double and add $step.',
      hintHi: mult == 1 ? 'अंतर +$step बढ़ रहा है।' : 'दोगुना कर $step जोड़ें।',
      figureSpec: {
        'type': 'number_series',
        'blocks': [...terms.sublist(0, 5).map((e) => '$e'), '?'],
        'diffs': diffs,
      },
      examCategory: 'SSC',
    );
  }

  static ReasoningQuestion _genCodingQuestion(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    const words = ['TRAIN', 'SMART', 'BRAIN', 'LOGIC', 'SPEED', 'POWER', 'RANK', 'EXAM', 'SOLVE', 'QUICK'];
    final w1 = words[rng.nextInt(words.length)];
    final w2 = words[(words.indexOf(w1) + 3) % words.length];
    final shift = (diff == DifficultyLevel.easy ? 1 : (rng.nextInt(3) + 2));

    String encode(String s) => String.fromCharCodes(
          s.codeUnits.map((c) => 65 + ((c - 65 + shift) % 26)),
        );

    final coded1 = encode(w1);
    final answer = encode(w2);
    final distractors = <String>{answer};
    int k = 1;
    while (distractors.length < 4) {
      final alt = String.fromCharCodes(
        w2.codeUnits.map((c) => 65 + ((c - 65 + shift + k) % 26)),
      );
      distractors.add(alt);
      k++;
    }
    final opts = distractors.toList()..shuffle(rng);
    return ReasoningQuestion(
      id: 'gen_${topicId}_$serial',
      topicId: topicId,
      subtopic: 'Shift Cipher (+$shift)',
      question: 'In a code language, $w1 is written as $coded1. How is $w2 written?',
      questionHi: 'एक कूट भाषा में $w1 को $coded1 लिखा जाता है। $w2 को कैसे लिखा जाएगा?',
      options: opts,
      optionsHi: opts,
      correctIndex: opts.indexOf(answer),
      explanation: 'Every letter shifts +$shift positions forward in the alphabet, turning $w2 into $answer.',
      explanationHi: 'प्रत्येक अक्षर वर्णमाला में +$shift स्थान आगे बढ़ता है, अतः $w2 → $answer।',
      shortcutTrick: 'Check the shift of the first and last letter.',
      shortcutTrickHi: 'पहले और अंतिम अक्षर के अंतर की जांच करें।',
      difficulty: diff,
      hint: 'Shift every letter by +$shift.',
      hintHi: 'प्रत्येक अक्षर को +$shift आगे बढ़ाएँ।',
      figureSpec: {
        'type': 'coding',
        'sampleFrom': w1,
        'sampleTo': coded1,
        'target': w2,
        'answerWord': answer,
      },
      examCategory: 'SSC',
    );
  }

  static ReasoningQuestion _genDirectionQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    const triplets = [
      [3, 4, 5],
      [6, 8, 10],
      [5, 12, 13],
      [8, 15, 17],
    ];
    final t = triplets[rng.nextInt(triplets.length)];
    final n = t[0];
    final e = t[1];
    final hyp = t[2];
    final answer = '$hyp km North-East';
    final opts = [
      answer,
      '${n + e} km North-East',
      '$hyp km South-West',
      '${(e - n).abs() + 2} km North',
    ]..shuffle(rng);

    return ReasoningQuestion(
      id: 'gen_dir_$serial',
      topicId: 'direction_distance',
      subtopic: 'Right-Angle Displacement',
      question: 'A student walks $n km North and then turns East to walk $e km. Find the shortest distance & direction from start.',
      questionHi: 'एक छात्र $n किमी उत्तर चलता है और फिर पूर्व मुड़कर $e किमी चलता है। प्रारंभ बिंदु से न्यूनतम दूरी व दिशा बताएँ।',
      options: opts,
      optionsHi: opts,
      correctIndex: opts.indexOf(answer),
      explanation: 'Shortest distance = √($n² + $e²) = $hyp km toward North-East.',
      explanationHi: 'न्यूनतम दूरी = √($n² + $e²) = $hyp किमी उत्तर-पूर्व।',
      shortcutTrick: 'Recognize the $n-$e-$hyp Pythagorean triplet.',
      shortcutTrickHi: '$n-$e-$hyp पाइथागोरस त्रिक पहचानें।',
      difficulty: diff,
      hint: 'Apply Pythagoras theorem: √($n² + $e²).',
      hintHi: 'पाइथागोरस प्रमेय लगाएँ: √($n² + $e²)।',
      figureSpec: {
        'type': 'direction_grid',
        'moves': ['N:$n', 'E:$e'],
        'targetX': e,
        'targetY': n,
      },
      examCategory: 'Police',
    );
  }

  static ReasoningQuestion _genClockQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final h = rng.nextInt(11) + 1;
    final mins = [0, 10, 20, 30, 40, 50][rng.nextInt(6)];
    final raw = (30 * h - 5.5 * mins).abs();
    final angle = raw > 180 ? 360 - raw : raw;
    final formatted = angle == angle.roundToDouble() ? '${angle.toInt()}°' : '${angle.toStringAsFixed(1)}°';
    final opts = {
      formatted,
      '${((angle + 15) % 180).toInt()}°',
      '${((angle + 30) % 180).toInt()}°',
      '${((angle + 45) % 180).toInt()}°',
    }.toList();
    while (opts.length < 4) {
      opts.add('${opts.length * 18}°');
    }
    opts.shuffle(rng);
    final minStr = mins.toString().padLeft(2, '0');
    return ReasoningQuestion(
      id: 'gen_clk_$serial',
      topicId: 'clock',
      subtopic: 'Hand Angle',
      question: 'Find the smaller angle between hour and minute hands at $h:$minStr.',
      questionHi: '$h:$minStr बजे घंटे और मिनट की सुई के बीच का छोटा कोण ज्ञात करें।',
      options: opts,
      optionsHi: opts,
      correctIndex: opts.indexOf(formatted),
      explanation: '|30×$h - 5.5×$mins| = $raw° (smaller angle = $formatted).',
      explanationHi: '|30×$h - 5.5×$mins| = $raw° (छोटा कोण = $formatted)।',
      shortcutTrick: 'Formula: |30H - 5.5M|; if > 180°, subtract from 360°.',
      shortcutTrickHi: 'सूत्र: |30H - 5.5M|; यदि 180° से अधिक हो तो 360° से घटाएँ।',
      difficulty: diff,
      hint: 'Compute |30×$h - 5.5×$mins|.',
      hintHi: '|30×$h - 5.5×$mins| की गणना करें।',
      examCategory: 'Railway',
    );
  }

  static ReasoningQuestion _genCalendarQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const daysHi = ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'];
    final startIdx = rng.nextInt(7);
    final jumpDays = [10, 15, 22, 30, 45, 62][rng.nextInt(6)];
    final ansIdx = (startIdx + jumpDays) % 7;
    final optsIdx = <int>{ansIdx};
    while (optsIdx.length < 4) {
      optsIdx.add(rng.nextInt(7));
    }
    final list = optsIdx.toList()..shuffle(rng);
    return ReasoningQuestion(
      id: 'gen_cal_$serial',
      topicId: 'calendar',
      subtopic: 'Odd Days After N Days',
      question: 'If today is ${days[startIdx]}, what day of the week will it be after $jumpDays days?',
      questionHi: 'यदि आज ${daysHi[startIdx]} है, तो $jumpDays दिन बाद सप्ताह का कौन-सा दिन होगा?',
      options: list.map((i) => days[i]).toList(),
      optionsHi: list.map((i) => daysHi[i]).toList(),
      correctIndex: list.indexOf(ansIdx),
      explanation: '$jumpDays ÷ 7 gives remainder ${jumpDays % 7} odd days. ${days[startIdx]} + ${jumpDays % 7} = ${days[ansIdx]}.',
      explanationHi: '$jumpDays ÷ 7 का शेष ${jumpDays % 7} विषम दिन है। ${daysHi[startIdx]} + ${jumpDays % 7} = ${daysHi[ansIdx]}।',
      shortcutTrick: 'Always take Remainder = Days mod 7.',
      shortcutTrickHi: 'हमेशा दिनों को 7 से भाग देकर शेषफल लें।',
      difficulty: diff,
      hint: 'Divide $jumpDays by 7 and add the remainder.',
      hintHi: '$jumpDays को 7 से भाग दें और शेषफल जोड़ें।',
      examCategory: 'SSC',
    );
  }

  static ReasoningQuestion _genMirrorClockQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final h = rng.nextInt(10) + 1;
    final m = [10, 15, 20, 25, 35, 45][rng.nextInt(6)];
    final mh = 11 - h;
    final mm = 60 - m;
    final given = '$h:${m.toString().padLeft(2, '0')}';
    final ans = '$mh:${mm.toString().padLeft(2, '0')}';
    final opts = {
      ans,
      '${mh + 1}:${mm.toString().padLeft(2, '0')}',
      '$mh:${(mm - 10).abs().toString().padLeft(2, '0')}',
      '${(mh - 1).abs()}:${mm.toString().padLeft(2, '0')}',
    }.toList()
      ..shuffle(rng);
    return ReasoningQuestion(
      id: 'gen_mir_$serial',
      topicId: 'mirror_images',
      subtopic: 'Mirror Time',
      question: 'A clock reads $given. What time is seen in a vertical mirror?',
      questionHi: 'एक घड़ी में $given बजे हैं। ऊर्ध्वाधर दर्पण में क्या समय दिखेगा?',
      options: opts,
      optionsHi: opts,
      correctIndex: opts.indexOf(ans),
      explanation: '11:60 - $given = $ans.',
      explanationHi: '11:60 - $given = $ans।',
      shortcutTrick: 'Subtract from 11:60!',
      shortcutTrickHi: '11:60 में से घटाएँ!',
      difficulty: diff,
      hint: '11:60 minus $given.',
      hintHi: '11:60 में से $given घटाएँ।',
      figureSpec: {
        'type': 'mirror_water',
        'mode': 'mirror',
        'shape': 'arrow_clock',
        'label': given,
      },
      examCategory: 'Railway',
    );
  }

  static ReasoningQuestion _genMatrixQuestion(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final a1 = rng.nextInt(5) + 2;
    final b1 = rng.nextInt(5) + 3;
    final a2 = rng.nextInt(5) + 4;
    final b2 = rng.nextInt(5) + 2;
    final a3 = rng.nextInt(6) + 3;
    final b3 = rng.nextInt(6) + 3;
    final c1 = a1 * b1 + 2;
    final c2 = a2 * b2 + 2;
    final ans = a3 * b3 + 2;
    final opts = _uniqueOptions(ans, rng, step: 3);
    return ReasoningQuestion(
      id: 'gen_${topicId}_$serial',
      topicId: topicId,
      subtopic: 'Row Product Matrix',
      question: 'Find missing number in the matrix:\n[$a1, $b1, $c1]\n[$a2, $b2, $c2]\n[$a3, $b3, ?]',
      questionHi: 'मैट्रिक्स में लुप्त संख्या ज्ञात करें:\n[$a1, $b1, $c1]\n[$a2, $b2, $c2]\n[$a3, $b3, ?]',
      options: opts.map((e) => '$e').toList(),
      optionsHi: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(ans),
      explanation: 'Rule: (Col 1 × Col 2) + 2 = Col 3 => ($a3 × $b3) + 2 = $ans.',
      explanationHi: 'नियम: (पहला × दूसरा) + 2 = तीसरा => ($a3 × $b3) + 2 = $ans।',
      shortcutTrick: 'Test product ± small constant across Row 1 & Row 2.',
      shortcutTrickHi: 'पहली दो पंक्तियों में गुणनफल ± नियतांक की जांच करें।',
      difficulty: diff,
      hint: 'Multiply $a3 × $b3 then add 2.',
      hintHi: '$a3 × $b3 करके 2 जोड़ें।',
      figureSpec: {
        'type': 'matrix',
        'rows': [
          ['$a1', '$b1', '$c1'],
          ['$a2', '$b2', '$c2'],
          ['$a3', '$b3', '?'],
        ],
      },
      examCategory: 'SSC',
    );
  }

  static ReasoningQuestion _genMagicSquareQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final k = rng.nextInt(4) + 1;
    final grid = [
      [8 * k, 1 * k, 6 * k],
      [3 * k, 5 * k, 7 * k],
      [4 * k, 9 * k, 2 * k],
    ];
    final row = rng.nextInt(3);
    final col = rng.nextInt(3);
    final ans = grid[row][col];
    final display = grid
        .asMap()
        .entries
        .map((r) => r.value
            .asMap()
            .entries
            .map((c) => (r.key == row && c.key == col) ? '?' : '${c.value}')
            .toList())
        .toList();
    final magicSum = 15 * k;
    final opts = _uniqueOptions(ans, rng, step: k);
    return ReasoningQuestion(
      id: 'gen_mag_$serial',
      topicId: 'magic_square',
      subtopic: 'Magic Sum $magicSum',
      question: 'Complete the 3×3 magic square (each row/col/diagonal sums to $magicSum).',
      questionHi: '3×3 जादुई वर्ग पूरा करें (प्रत्येक पंक्ति/स्तंभ/विकर्ण का योग = $magicSum)।',
      options: opts.map((e) => '$e').toList(),
      optionsHi: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(ans),
      explanation: 'Every row sums to $magicSum. Subtract the other two entries in that row to get $ans.',
      explanationHi: 'प्रत्येक पंक्ति का योग $magicSum है। अतः लुप्त मान = $ans।',
      shortcutTrick: 'Pick the row or column with 2 known numbers and subtract from $magicSum.',
      shortcutTrickHi: 'जिस पंक्ति में 2 संख्याएँ ज्ञात हैं, उन्हें $magicSum से घटाएँ।',
      difficulty: diff,
      hint: 'Row sum must equal $magicSum.',
      hintHi: 'पंक्ति का योग $magicSum होना चाहिए।',
      figureSpec: {
        'type': 'matrix',
        'rows': display,
      },
      examCategory: 'CTET',
    );
  }

  static ReasoningQuestion _genArithmeticQuestion(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final cows = rng.nextInt(12) + 8;
    final hens = rng.nextInt(15) + 10;
    final heads = cows + hens;
    final legs = cows * 4 + hens * 2;
    final opts = _uniqueOptions(cows, rng, step: 2);
    return ReasoningQuestion(
      id: 'gen_${topicId}_$serial',
      topicId: topicId,
      subtopic: 'Heads & Legs / Operations',
      question: 'A shelter has goats and ducks totaling $heads heads and $legs legs. How many goats are there?',
      questionHi: 'एक बाड़े में बकरियाँ और बत्तखें हैं जिनके कुल $heads सिर और $legs पैर हैं। कितनी बकरियाँ हैं?',
      options: opts.map((e) => '$e').toList(),
      optionsHi: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(cows),
      explanation: '4-legged goats = ($legs ÷ 2) - $heads = ${legs ~/ 2} - $heads = $cows.',
      explanationHi: 'बकरियाँ = ($legs ÷ 2) - $heads = $cows।',
      shortcutTrick: 'Goats = (Legs ÷ 2) - Heads.',
      shortcutTrickHi: 'बकरियाँ = (पैर ÷ 2) - सिर।',
      difficulty: diff,
      hint: 'Divide legs by 2, then subtract heads.',
      hintHi: 'पैरों को आधा करके सिर घटाएँ।',
      examCategory: 'Police',
    );
  }

  static ReasoningQuestion _genRankingQuestion(
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final total = rng.nextInt(30) + 25;
    final left = rng.nextInt(15) + 5;
    final right = total + 1 - left;
    final opts = _uniqueOptions(right, rng, step: 1);
    return ReasoningQuestion(
      id: 'gen_rank_$serial',
      topicId: 'ranking_order',
      subtopic: 'Position Formula',
      question: 'In a line of $total cadets, Neha is ${left}th from the left. What is her position from the right?',
      questionHi: '$total कैडेट्स की कतार में नेहा बाएँ से $leftवें स्थान पर है। दाएँ से उसका स्थान क्या होगा?',
      options: opts.map((e) => '${e}th').toList(),
      optionsHi: opts.map((e) => '$eवाँ').toList(),
      correctIndex: opts.indexOf(right),
      explanation: 'Right = Total + 1 - Left = $total + 1 - $left = $right.',
      explanationHi: 'दायाँ = कुल + 1 - बायाँ = $total + 1 - $left = $right।',
      shortcutTrick: 'Always do Total + 1 - Given Rank.',
      shortcutTrickHi: 'हमेशा कुल + 1 - दिया गया स्थान करें।',
      difficulty: diff,
      hint: '$total + 1 - $left.',
      hintHi: '$total + 1 - $left।',
      examCategory: 'SSC',
    );
  }

  static ReasoningQuestion _genCountingQuestion(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    if (topicId == 'counting_triangles') {
      final n = rng.nextInt(4) + 3; // 3..6 segments
      final ans = n * (n + 1) ~/ 2;
      final opts = _uniqueOptions(ans, rng, step: 2);
      return ReasoningQuestion(
        id: 'gen_tri_$serial',
        topicId: topicId,
        subtopic: 'Base Segment Formula',
        question: 'A triangle has ${n - 1} lines drawn from its top vertex dividing the base into $n parts. Count total triangles.',
        questionHi: 'एक त्रिभुज के शीर्ष से आधार पर ${n - 1} रेखाएँ खींचकर आधार को $n भागों में बाँटा गया है। कुल त्रिभुज गिनें।',
        options: opts.map((e) => '$e').toList(),
        optionsHi: opts.map((e) => '$e').toList(),
        correctIndex: opts.indexOf(ans),
        explanation: 'Total = $n × (${n + 1}) ÷ 2 = $ans.',
        explanationHi: 'कुल = $n × (${n + 1}) ÷ 2 = $ans।',
        shortcutTrick: 'Sum 1 + 2 + ... + $n.',
        shortcutTrickHi: '1 + 2 + ... + $n जोड़ें।',
        difficulty: diff,
        hint: 'Use n(n+1)/2 with n = $n.',
        hintHi: 'n = $n के साथ n(n+1)/2 सूत्र लगाएँ।',
        figureSpec: {
          'type': 'figure_studio',
          'kind': 'count_triangles_4',
        },
        examCategory: 'SSC',
      );
    } else {
      final n = rng.nextInt(3) + 2; // 2..4 grid
      int sum = 0;
      for (int i = 1; i <= n; i++) {
        sum += i * i;
      }
      final opts = _uniqueOptions(sum, rng, step: 2);
      return ReasoningQuestion(
        id: 'gen_sq_$serial',
        topicId: topicId,
        subtopic: 'n×n Grid Squares',
        question: 'How many total squares are in a $n×$n square grid?',
        questionHi: 'एक $n×$n वर्गाकार ग्रिड में कुल कितने वर्ग हैं?',
        options: opts.map((e) => '$e').toList(),
        optionsHi: opts.map((e) => '$e').toList(),
        correctIndex: opts.indexOf(sum),
        explanation: 'Sum of squares 1² + ... + $n² = $sum.',
        explanationHi: 'वर्गों का योग 1² + ... + $n² = $sum।',
        shortcutTrick: 'Add 1² + 2² + ... + $n².',
        shortcutTrickHi: '1² + 2² + ... + $n² जोड़ें।',
        difficulty: diff,
        hint: 'Include 1×1, 2×2 up to $n×$n squares.',
        hintHi: '1×1, 2×2 से लेकर $n×$n तक सभी वर्ग गिनें।',
        figureSpec: {
          'type': 'figure_studio',
          'kind': 'count_squares_3x3',
        },
        examCategory: 'Railway',
      );
    }
  }

  static ReasoningQuestion _genDiceQuestion(
    String topicId,
    DifficultyLevel diff,
    Random rng,
    int serial,
  ) {
    final face = rng.nextInt(6) + 1;
    final opp = 7 - face;
    final opts = _uniqueOptions(opp, rng, step: 1, minVal: 1, maxVal: 6);
    return ReasoningQuestion(
      id: 'gen_dice_$serial',
      topicId: topicId,
      subtopic: 'Standard Cube Opposite',
      question: 'On a standard dice where opposite faces sum to 7, which number lies opposite to $face?',
      questionHi: 'एक मानक पासे में जहाँ विपरीत फलकों का योग 7 होता है, $face के विपरीत क्या होगा?',
      options: opts.map((e) => '$e').toList(),
      optionsHi: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(opp),
      explanation: '7 - $face = $opp.',
      explanationHi: '7 - $face = $opp।',
      shortcutTrick: 'Opposite = 7 - Face.',
      shortcutTrickHi: 'विपरीत = 7 - अंक।',
      difficulty: diff,
      hint: 'Standard dice pairs sum to 7.',
      hintHi: 'मानक पासे के विपरीत जोड़ों का योग 7 होता है।',
      figureSpec: {
        'type': 'dice3d',
        'front': face,
        'top': (face % 6) + 1,
        'right': ((face + 1) % 6) + 1,
      },
      examCategory: 'SSC',
    );
  }

  static List<int> _uniqueOptions(
    int correct,
    Random rng, {
    int step = 3,
    int minVal = 1,
    int maxVal = 99999,
  }) {
    final set = <int>{correct};
    int offset = 1;
    while (set.length < 4) {
      final cand = (offset % 2 == 0) ? correct + offset * step : correct - offset * step;
      if (cand >= minVal && cand <= maxVal) {
        set.add(cand);
      } else {
        set.add(correct + offset * step + 1);
      }
      offset++;
    }
    return set.toList()..shuffle(rng);
  }
}
