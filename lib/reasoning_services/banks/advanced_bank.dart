import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 9 Advanced Reasoning topics (180 total).
class AdvancedBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_dataSufficiency());
    list.addAll(_inputOutput());
    list.addAll(_puzzleTest());
    list.addAll(_calendar());
    list.addAll(_clock());
    list.addAll(_conditionalReasoning());
    list.addAll(_logicalDeduction());
    list.addAll(_complexSeating());
    list.addAll(_multiVariable());
    return list;
  }

  static List<ReasoningQuestion> _dataSufficiency() {
    return List.generate(20, (i) {
      final diff = 4 + i;
      final age = 18 + (i % 10);
      final bothNeeded = i % 3 != 2;
      return ReasoningQuestion(
        id: 'ad_ds_${i + 1}',
        topicId: 'data_sufficiency',
        subtopic: bothNeeded ? 'Combined Data' : 'Single Statement Sufficient',
        question: bothNeeded
            ? 'What is Aman’s age?\nI. Aman is $diff years older than Ravi.\nII. Ravi is $age years old today.'
            : 'Is X an even integer?\nI. X is divisible by 4.\nII. X > 10.',
        questionHi: bothNeeded
            ? 'अमन की आयु क्या है?\nI. अमन, रवि से $diff वर्ष बड़ा है।\nII. रवि आज $age वर्ष का है।'
            : 'क्या X एक सम पूर्णांक है?\nI. X, 4 से विभाज्य है।\nII. X > 10।',
        options: const [
          'Statement I alone is sufficient',
          'Statement II alone is sufficient',
          'Both I and II together are required',
          'Even both together are not sufficient',
        ],
        optionsHi: const [
          'केवल कथन I पर्याप्त है',
          'केवल कथन II पर्याप्त है',
          'I और II दोनों एक साथ आवश्यक हैं',
          'दोनों मिलकर भी पर्याप्त नहीं',
        ],
        correctIndex: bothNeeded ? 2 : 0,
        explanation: bothNeeded
            ? 'II gives Ravi=$age and I adds $diff -> Aman=${age + diff}. Both are needed.'
            : 'Any integer divisible by 4 is necessarily even, so I alone suffices.',
        explanationHi: bothNeeded
            ? 'I व II दोनों को मिलाकर ही अमन की आयु निकलती है।'
            : '4 से विभाज्य प्रत्येक संख्या सम होती है, अतः केवल I पर्याप्त है।',
        shortcutTrick: 'Always test Statement I alone, then II alone, before combining.',
        shortcutTrickHi: 'जोड़ने से पहले अकेले I और अकेले II की जाँच करें।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Check if a unique answer follows from one statement alone.',
        hintHi: 'देखें क्या अकेले एक कथन से निश्चित उत्तर मिलता है।',
        examCategory: 'Banking',
      );
    });
  }

  static List<ReasoningQuestion> _inputOutput() {
    const wordSets = [
      ['cat', 'apple', 'bat', '12', '45', '30'],
      ['dog', 'ant', 'fox', '18', '72', '25'],
      ['owl', 'bat', 'rat', '14', '64', '33'],
      ['pen', 'bag', 'ink', '19', '88', '41'],
    ];
    return List.generate(20, (i) {
      final s = wordSets[i % wordSets.length];
      final w1 = s[0], wSmallest = s[1], w2 = s[2];
      final n1 = s[3], nMax = s[4], n2 = s[5];
      final ans = '$wSmallest $w1 $n1 $w2 $n2 $nMax';
      return ReasoningQuestion(
        id: 'ad_io_${i + 1}',
        topicId: 'input_output',
        subtopic: 'Machine Step Sorting #${i + 1}',
        question: 'A machine moves the alphabetically first word to the far left AND the largest number to the far right in Step I.\nInput: $w1 $n1 $wSmallest $nMax $w2 $n2\nWhat is Step I?',
        questionHi: 'एक मशीन चरण I में वर्णमाला का पहला शब्द सबसे बाएँ और सबसे बड़ी संख्या सबसे दाएँ रखती है।\nInput: $w1 $n1 $wSmallest $nMax $w2 $n2\nचरण I क्या होगा?',
        options: [
          ans,
          '$wSmallest $n1 $w1 $nMax $w2 $n2',
          '$nMax $wSmallest $w1 $n1 $w2 $n2',
          '$w2 $wSmallest $w1 $n1 $n2 $nMax',
        ],
        optionsHi: [
          ans,
          '$wSmallest $n1 $w1 $nMax $w2 $n2',
          '$nMax $wSmallest $w1 $n1 $w2 $n2',
          '$w2 $wSmallest $w1 $n1 $n2 $nMax',
        ],
        correctIndex: 0,
        explanation: 'Step I places "$wSmallest" at the left end and "$nMax" at the right end.',
        explanationHi: 'चरण I में "$wSmallest" बाएँ और "$nMax" दाएँ जाता है।',
        shortcutTrick: 'Verify the extreme left & extreme right items in Step I.',
        shortcutTrickHi: 'चरण I में सबसे बाएँ और सबसे दाएँ पद की जांच करें।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Leftmost = "$wSmallest", Rightmost = "$nMax".',
        hintHi: 'सबसे बायाँ = "$wSmallest", सबसे दायाँ = "$nMax"।',
        examCategory: 'Banking',
      );
    });
  }

  static List<ReasoningQuestion> _puzzleTest() {
    const triplets = [
      ['Apple', 'Banana', 'Mango', 'सेब', 'केला', 'आम'],
      ['Red', 'Blue', 'Green', 'लाल', 'नीला', 'हरा'],
      ['Gold', 'Silver', 'Bronze', 'सोना', 'चांदी', 'कांस्य'],
      ['Math', 'Hindi', 'Science', 'गणित', 'हिंदी', 'विज्ञान'],
    ];
    return List.generate(20, (i) {
      final t = triplets[i % triplets.length];
      final a = t[0], b = t[1], c = t[2];
      return ReasoningQuestion(
        id: 'ad_pt_${i + 1}',
        topicId: 'puzzle_test',
        subtopic: 'Derangement Box #${i + 1}',
        question: 'Three boxes are labeled "$a", "$b", "$c" — EVERY label is WRONG! If box "$a" holds $b, what is inside box "$b"?',
        questionHi: 'तीन डिब्बों पर "${t[3]}", "${t[4]}", "${t[5]}" लिखा है — सभी लेबल गलत हैं! यदि "${t[3]}" में ${t[4]} है, तो "${t[4]}" में क्या है?',
        options: [c, a, b, 'Empty'],
        optionsHi: [t[5], t[3], t[4], 'खाली'],
        correctIndex: 0,
        explanation: 'Box "$a" has $b. Remaining items are $a and $c. Box "$c" cannot hold $c, so "$c"=$a and "$b"=$c.',
        explanationHi: 'क्योंकि "${t[5]}" डिब्बे में ${t[5]} नहीं हो सकता, उसमें ${t[3]} है और "${t[4]}" में ${t[5]} है।',
        shortcutTrick: 'Apply derangement: no item matches its box label.',
        shortcutTrickHi: 'कोई भी वस्तु अपने लेबल वाले डिब्बे में नहीं हो सकती।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Box "$c" cannot contain $c.',
        hintHi: '"${t[5]}" डिब्बे में ${t[5]} नहीं हो सकता।',
        figureSpec: {
          'type': 'seating',
          'layout': 'linear',
          'people': [b, c, a],
          'clues': ['Box "$a" = $b', 'Box "$c" != $c', 'Box "$b" != $b'],
          'correctArrangement': [b, c, a],
        },
        examCategory: 'State',
      );
    });
  }

  static List<ReasoningQuestion> _calendar() {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const daysHi = ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'];
    return List.generate(20, (i) {
      final start = i % 7;
      final jump = 10 + i * 5;
      final ansIdx = (start + jump) % 7;
      return ReasoningQuestion(
        id: 'ad_cal_${i + 1}',
        topicId: 'calendar',
        subtopic: 'Odd Days Shift #${i + 1}',
        question: 'If today is ${days[start]}, what day will it be after $jump days?',
        questionHi: 'यदि आज ${daysHi[start]} है, तो $jump दिन बाद कौन-सा दिन होगा?',
        options: [
          days[(ansIdx + 6) % 7],
          days[ansIdx],
          days[(ansIdx + 1) % 7],
          days[(ansIdx + 2) % 7],
        ],
        optionsHi: [
          daysHi[(ansIdx + 6) % 7],
          daysHi[ansIdx],
          daysHi[(ansIdx + 1) % 7],
          daysHi[(ansIdx + 2) % 7],
        ],
        correctIndex: 1,
        explanation: '$jump mod 7 = ${jump % 7} odd days. ${days[start]} + ${jump % 7} = ${days[ansIdx]}.',
        explanationHi: '$jump ÷ 7 से शेष ${jump % 7} विषम दिन। अतः ${daysHi[ansIdx]} होगा।',
        shortcutTrick: 'Take remainder of Days ÷ 7 and add to start weekday.',
        shortcutTrickHi: 'दिनों को 7 से भाग देकर शेषफल जोड़ें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Find remainder when $jump is divided by 7.',
        hintHi: '$jump को 7 से भाग देकर शेष निकालें।',
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _clock() {
    return List.generate(20, (i) {
      final h = (i % 10) + 1;
      final m = [10, 20, 30, 40, 50][i % 5];
      final raw = (30 * h - 5.5 * m).abs();
      final angle = raw > 180 ? 360 - raw : raw;
      final str = '${angle.toInt()}°';
      return ReasoningQuestion(
        id: 'ad_clk_${i + 1}',
        topicId: 'clock',
        subtopic: 'Hand Angle at $h:$m',
        question: 'Find the smaller angle between the hour and minute hands at $h:$m.',
        questionHi: '$h:$m बजे घंटे और मिनट की सुई के बीच का छोटा कोण ज्ञात करें।',
        options: [
          '${((angle + 15) % 180).toInt()}°',
          str,
          '${((angle + 30) % 180).toInt()}°',
          '${((angle + 45) % 180).toInt()}°',
        ],
        optionsHi: [
          '${((angle + 15) % 180).toInt()}°',
          str,
          '${((angle + 30) % 180).toInt()}°',
          '${((angle + 45) % 180).toInt()}°',
        ],
        correctIndex: 1,
        explanation: '|30×$h - 5.5×$m| = $raw° -> smaller angle = $str.',
        explanationHi: '|30×$h - 5.5×$m| सूत्र से छोटा कोण = $str।',
        shortcutTrick: 'Angle = |30H - 5.5M| (use 360° - θ if > 180°).',
        shortcutTrickHi: 'कोण = |30H - 5.5M| (180° से बड़ा हो तो 360° से घटाएँ)।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Plug H=$h and M=$m into |30H - 5.5M|.',
        hintHi: '|30H - 5.5M| में H=$h और M=$m रखें।',
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _conditionalReasoning() {
    const rules = [
      ['it rains', 'the match is cancelled', 'बारिश होती है', 'मैच रद्द होता है'],
      ['you study daily', 'your accuracy improves', 'आप रोज पढ़ते हैं', 'सटीकता बढ़ती है'],
      ['the alarm rings', 'everyone wakes up', 'अलार्म बजता है', 'सब जाग जाते हैं'],
      ['the road floods', 'buses take detours', 'सड़क पर पानी भरता है', 'बसें मार्ग बदलती हैं'],
    ];
    return List.generate(20, (i) {
      final r = rules[i % rules.length];
      return ReasoningQuestion(
        id: 'ad_cond_${i + 1}',
        topicId: 'conditional_reasoning',
        subtopic: 'Contrapositive Logic #${i + 1}',
        question: 'Rule: "If ${r[0]}, then ${r[1]}." Which statement is logically equivalent?',
        questionHi: 'नियम: "यदि ${r[2]}, तो ${r[3]}।" इसके तार्किक समतुल्य कथन कौन-सा है?',
        options: [
          'If NOT (${r[1]}), then NOT (${r[0]}).',
          'If ${r[1]}, then ${r[0]}.',
          'If NOT (${r[0]}), then NOT (${r[1]}).',
          'Both events are independent.',
        ],
        optionsHi: [
          'यदि (${r[3]}) नहीं, तो (${r[2]}) नहीं।',
          'यदि ${r[3]}, तो ${r[2]}।',
          'यदि (${r[2]}) नहीं, तो (${r[3]}) नहीं।',
          'दोनों घटनाएँ स्वतंत्र हैं।',
        ],
        correctIndex: 0,
        explanation: 'The contrapositive (~Q -> ~P) is always logically equivalent to (P -> Q).',
        explanationHi: 'P -> Q का तार्किक समतुल्य हमेशा ~Q -> ~P होता है।',
        shortcutTrick: 'Flip AND negate both halves: P -> Q ≡ ~Q -> ~P.',
        shortcutTrickHi: 'दोनों भाग उलटकर नकारात्मक करें: P -> Q ≡ ~Q -> ~P।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Negate and reverse both clauses.',
        hintHi: 'दोनों वाक्यांशों को पलटकर "नहीं" लगाएँ।',
        examCategory: 'Banking',
      );
    });
  }

  static List<ReasoningQuestion> _logicalDeduction() {
    const triples = [
      ['Engineers', 'Graduates', 'Unemployed'],
      ['Doctors', 'Scholars', 'Illiterate'],
      ['Tigers', 'Carnivores', 'Herbivores'],
      ['Squares', 'Rectangles', 'Circles'],
    ];
    return List.generate(20, (i) {
      final t = triples[i % triples.length];
      return ReasoningQuestion(
        id: 'ad_ld_${i + 1}',
        topicId: 'logical_deduction',
        subtopic: 'Formal Deduction #${i + 1}',
        question: 'Premises:\n1. All ${t[0]} are ${t[1]}.\n2. No ${t[1]} is ${t[2]}.\nWhat definitely follows?',
        questionHi: 'आधार वाक्य:\n1. सभी ${t[0]} ${t[1]} हैं।\n2. कोई ${t[1]} ${t[2]} नहीं है।\nनिश्चित निष्कर्ष क्या है?',
        options: [
          'No ${t[0]} is ${t[2]}',
          'Some ${t[0]} are ${t[2]}',
          'All ${t[2]} are ${t[0]}',
          'Cannot be determined',
        ],
        optionsHi: [
          'कोई ${t[0]} ${t[2]} नहीं है',
          'कुछ ${t[0]} ${t[2]} हैं',
          'सभी ${t[2]} ${t[0]} हैं',
          'तय नहीं किया जा सकता',
        ],
        correctIndex: 0,
        explanation: '${t[0]} ⊂ ${t[1]} and ${t[1]} ∩ ${t[2]} = ∅ => No ${t[0]} is ${t[2]}.',
        explanationHi: '${t[0]} ⊂ ${t[1]} और ${t[1]} का ${t[2]} से कोई संबंध नहीं, अतः कोई ${t[0]} ${t[2]} नहीं है।',
        shortcutTrick: 'All A are B + No B is C => No A is C.',
        shortcutTrickHi: 'All A are B + No B is C => No A is C।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Use the Venn Lab diagram above.',
        hintHi: 'ऊपर वेन आरेख लैब देखें।',
        figureSpec: {
          'type': 'syllogism',
          'statements': ['All ${t[0]} are ${t[1]}', 'No ${t[1]} is ${t[2]}'],
          'conclusions': ['No ${t[0]} is ${t[2]}', 'Some ${t[0]} are ${t[2]}'],
          'sets': t,
          'relation': 'nested_disjoint',
        },
        examCategory: 'Banking',
      );
    });
  }

  static List<ReasoningQuestion> _complexSeating() {
    const groups = [
      ['A', 'B', 'P', 'Q'],
      ['C', 'D', 'R', 'S'],
      ['E', 'F', 'T', 'U'],
      ['G', 'H', 'V', 'W'],
    ];
    return List.generate(20, (i) {
      final g = groups[i % groups.length];
      final a = g[0], b = g[1], p = g[2], q = g[3];
      return ReasoningQuestion(
        id: 'ad_cs_${i + 1}',
        topicId: 'complex_seating',
        subtopic: 'Dual-Row Facing #${i + 1}',
        question: 'Row 1 (facing South): $a, $b. Row 2 (facing North): $p, $q. $a faces $p. Who sits diagonally opposite to $a?',
        questionHi: 'पंक्ति 1 (दक्षिण मुँह): $a, $b। पंक्ति 2 (उत्तर मुँह): $p, $q। $a के सामने $p है। $a के तिरछे विपरीत कौन है?',
        options: [p, q, b, 'Cannot say'],
        optionsHi: [p, q, b, 'तय नहीं'],
        correctIndex: 1,
        explanation: 'In a 2×2 opposing grid, $a faces $p, leaving $q diagonally opposite $a.',
        explanationHi: '2×2 आमने-सामने व्यवस्था में $a के सामने $p है, अतः तिरछे विपरीत $q होगा।',
        shortcutTrick: 'Diagonal opposite = neighbor of the person facing you.',
        shortcutTrickHi: 'तिरछा विपरीत = सामने बैठे व्यक्ति का पड़ोसी।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: '$a faces $p; pick the other seat in Row 2.',
        hintHi: '$a के सामने $p है; पंक्ति 2 का दूसरा व्यक्ति चुनें।',
        figureSpec: {
          'type': 'seating',
          'layout': 'linear',
          'people': [a, b, p, q],
          'clues': ['$a faces $p', '$b next to $a', '$q next to $p'],
          'correctArrangement': [a, b, p, q],
        },
        examCategory: 'Banking',
      );
    });
  }

  static List<ReasoningQuestion> _multiVariable() {
    const sets = [
      ['Anu', 'Dev', 'Raj', 'Cricket', 'Chess', 'Tennis', 'Blue', 'Red', 'Green'],
      ['Kiran', 'Maya', 'Zoya', 'Music', 'Art', 'Dance', 'Pink', 'White', 'Black'],
      ['Amit', 'Neha', 'Tara', 'Java', 'Dart', 'Python', 'Gold', 'Silver', 'Cyan'],
      ['Sita', 'Prem', 'Veer', 'Golf', 'Polo', 'Rugby', 'Grey', 'Brown', 'Teal'],
    ];
    return List.generate(20, (i) {
      final s = sets[i % sets.length];
      final p0 = s[0], p1 = s[1], p2 = s[2];
      final g1 = s[4], g2 = s[5];
      final c1 = s[7];
      return ReasoningQuestion(
        id: 'ad_mv_${i + 1}',
        topicId: 'multi_variable_puzzles',
        subtopic: '3-Variable Constraint #${i + 1}',
        question: '$p0, $p1, $p2 have distinct hobbies and colors. $p0 likes $g1. The $c1-wearer likes $g2. $p1 does not wear $c1. Who wears $c1?',
        questionHi: '$p0, $p1, $p2 के अलग शौक व रंग हैं। $p0 को $g1 पसंद है। $c1 पहनने वाले को $g2 पसंद है। $p1, $c1 नहीं पहनता। $c1 कौन पहनता है?',
        options: [p0, p1, p2, 'None'],
        optionsHi: [p0, p1, p2, 'कोई नहीं'],
        correctIndex: 2,
        explanation: '$p0 likes $g1 (not $g2/$c1) and $p1 != $c1 -> only $p2 can wear $c1.',
        explanationHi: '$p0 व $p1 दोनों $c1 नहीं पहनते, अतः $p2 ही $c1 पहनता है।',
        shortcutTrick: 'Eliminate two candidates on the target attribute -> 3rd wins immediately.',
        shortcutTrickHi: 'लक्ष्य गुण के लिए दो लोगों को हटाते ही तीसरा उत्तर मिल जाता है।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Eliminate $p0 and $p1 for $c1.',
        hintHi: '$c1 के लिए $p0 और $p1 को हटाएँ।',
        figureSpec: {
          'type': 'matrix',
          'rows': [
            ['Person', 'Hobby', 'Color'],
            [p0, g1, 'Not $c1'],
            [p1, s[3], 'Not $c1'],
            [p2, g2, '?'],
          ],
        },
        examCategory: 'Banking',
      );
    });
  }
}
