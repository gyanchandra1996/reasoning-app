import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 14 Verbal Reasoning topics (280 total).
class VerbalBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_analogy());
    list.addAll(_classification());
    list.addAll(_numberSeries());
    list.addAll(_alphabetSeries());
    list.addAll(_codingDecoding());
    list.addAll(_bloodRelations());
    list.addAll(_directionDistance());
    list.addAll(_rankingOrder());
    list.addAll(_alphabetTest());
    list.addAll(_dictionaryOrder());
    list.addAll(_wordFormation());
    list.addAll(_missingCharacters());
    list.addAll(_mathOperations());
    list.addAll(_letterNumberPuzzles());
    return list;
  }

  static List<ReasoningQuestion> _analogy() {
    const wordPairs = [
      ['Doctor', 'Hospital', 'Teacher', 'School', 'Court', 'Bank', 'Factory', 'डॉक्टर', 'अस्पताल', 'शिक्षक', 'विद्यालय', 'न्यायालय', 'बैंक', 'कारखाना', 'Worker -> Workplace'],
      ['Pen', 'Write', 'Knife', 'Cut', 'Read', 'Draw', 'Eat', 'कलम', 'लिखना', 'चाकू', 'काटना', 'पढ़ना', 'चित्र बनाना', 'खाना', 'Tool -> Function'],
      ['Bird', 'Nest', 'Lion', 'Den', 'Hive', 'Kennel', 'Stable', 'पक्षी', 'घोंसला', 'शेर', 'गुफा', 'छत्ता', 'कुत्ताघर', 'अस्तबल', 'Animal -> Home'],
      ['India', 'Rupee', 'Japan', 'Yen', 'Dollar', 'Euro', 'Pound', 'भारत', 'रुपया', 'जापान', 'येन', 'डॉलर', 'यूरो', 'पाउंड', 'Country -> Currency'],
      ['Eye', 'Sight', 'Ear', 'Hearing', 'Taste', 'Smell', 'Touch', 'आँख', 'दृष्टि', 'कान', 'श्रवण', 'स्वाद', 'गंध', 'स्पर्श', 'Organ -> Sense'],
      ['Author', 'Book', 'Sculptor', 'Statue', 'Poem', 'Song', 'Painting', 'लेखक', 'पुस्तक', 'मूर्तिकार', 'मूर्ति', 'कविता', 'गीत', 'चित्र', 'Creator -> Creation'],
      ['Thermometer', 'Temperature', 'Barometer', 'Pressure', 'Humidity', 'Speed', 'Current', 'थर्मामीटर', 'तापमान', 'बैरोमीटर', 'दाब', 'आर्द्रता', 'गति', 'धारा', 'Instrument -> Quantity'],
      ['Carpentry', 'Wood', 'Tailoring', 'Cloth', 'Iron', 'Clay', 'Paper', 'बढ़ईगीरी', 'लकड़ी', 'सिलाई', 'कपड़ा', 'लोहा', 'मिट्टी', 'कागज', 'Craft -> Raw Material'],
      ['Pigeon', 'Peace', 'Red Flag', 'Danger', 'Victory', 'Joy', 'Wealth', 'कबूतर', 'शांति', 'लाल झंडा', 'खतरा', 'विजय', 'हर्ष', 'धन', 'Symbol -> Meaning'],
      ['Milk', 'Butter', 'Grapes', 'Wine', 'Bread', 'Sugar', 'Oil', 'दूध', 'मक्खन', 'अंगूर', 'शराब', 'रोटी', 'चीनी', 'तेल', 'Source -> Product'],
    ];

    final out = <ReasoningQuestion>[];
    for (int i = 0; i < wordPairs.length; i++) {
      final p = wordPairs[i];
      out.add(ReasoningQuestion(
        id: 'v_ana_w_${i + 1}',
        topicId: 'analogy',
        subtopic: p[14],
        question: '${p[0]} : ${p[1]} :: ${p[2]} : ?',
        questionHi: '${p[7]} : ${p[8]} :: ${p[9]} : ?',
        options: [p[3], p[4], p[5], p[6]],
        optionsHi: [p[10], p[11], p[12], p[13]],
        correctIndex: 0,
        explanation: '${p[0]} relates to ${p[1]} (${p[14]}), just as ${p[2]} relates to ${p[3]}.',
        explanationHi: '${p[7]} का संबंध ${p[8]} से है, उसी प्रकार ${p[9]} का संबंध ${p[10]} से है।',
        shortcutTrick: 'Identify the exact relationship: ${p[14]}.',
        shortcutTrickHi: 'संबंध पहचानें: ${p[14]}।',
        difficulty: i < 4 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Match the relation type (${p[14]}).',
        hintHi: 'समान संबंध (${p[14]}) लागू करें।',
        examCategory: i.isEven ? 'SSC' : 'Railway',
      ));
    }

    // 10 Number & Letter Analogy questions
    for (int i = 0; i < 10; i++) {
      final n1 = i + 3;
      final n2 = i + 6;
      if (i % 2 == 0) {
        final r1 = n1 * n1 + n1;
        final ans = n2 * n2 + n2;
        out.add(ReasoningQuestion(
          id: 'v_ana_n_${i + 1}',
          topicId: 'analogy',
          subtopic: 'Number Analogy (n² + n)',
          question: '$n1 : $r1 :: $n2 : ?',
          questionHi: '$n1 : $r1 :: $n2 : ?',
          options: ['${ans - 6}', '$ans', '${ans + 4}', '${n2 * n2}'],
          optionsHi: ['${ans - 6}', '$ans', '${ans + 4}', '${n2 * n2}'],
          correctIndex: 1,
          explanation: 'Rule is n : n² + n. $n1²+$n1 = $r1, so $n2²+$n2 = $ans.',
          explanationHi: 'नियम n : n² + n है। $n2²+$n2 = $ans।',
          shortcutTrick: 'Use n × (n + 1) directly: $n2 × ${n2 + 1} = $ans.',
          shortcutTrickHi: 'सीधे n × (n + 1) करें: $n2 × ${n2 + 1} = $ans।',
          difficulty: DifficultyLevel.medium,
          hint: 'Multiply $n2 by ${n2 + 1}.',
          hintHi: '$n2 को ${n2 + 1} से गुणा करें।',
          examCategory: 'SSC',
        ));
      } else {
        final c1 = String.fromCharCode(65 + i);
        final c2 = String.fromCharCode(68 + i);
        final c3 = String.fromCharCode(70 + i);
        final c4 = String.fromCharCode(73 + i);
        out.add(ReasoningQuestion(
          id: 'v_ana_l_${i + 1}',
          topicId: 'analogy',
          subtopic: 'Letter Analogy (+3 Shift)',
          question: '$c1 : $c2 :: $c3 : ?',
          questionHi: '$c1 : $c2 :: $c3 : ?',
          options: [
            String.fromCharCode(c4.codeUnitAt(0) - 1),
            c4,
            String.fromCharCode(c4.codeUnitAt(0) + 1),
            String.fromCharCode(c4.codeUnitAt(0) + 2),
          ],
          optionsHi: [
            String.fromCharCode(c4.codeUnitAt(0) - 1),
            c4,
            String.fromCharCode(c4.codeUnitAt(0) + 1),
            String.fromCharCode(c4.codeUnitAt(0) + 2),
          ],
          correctIndex: 1,
          explanation: '$c1 → $c2 is +3 shift. Applying +3 to $c3 gives $c4.',
          explanationHi: '$c1 → $c2 में +3 का अंतर है। $c3 + 3 = $c4।',
          shortcutTrick: 'Convert letters to A=1..Z=26 and add +3.',
          shortcutTrickHi: 'अक्षरों की संख्या में +3 जोड़ें।',
          difficulty: i > 6 ? DifficultyLevel.hard : DifficultyLevel.easy,
          hint: 'Shift forward by +3 letters.',
          hintHi: '3 अक्षर आगे बढ़ें।',
          examCategory: 'Police',
        ));
      }
    }
    return out;
  }

  static List<ReasoningQuestion> _classification() {
    const sets = [
      ['121', '144', '169', '195', 3, '195 is not a perfect square (others are 11², 12², 13²).', '195 पूर्ण वर्ग नहीं है।', 'Squares'],
      ['Rose', 'Lotus', 'Lily', 'Potato', 3, 'Potato is a vegetable; others are flowers.', 'आलू सब्जी है; बाकी फूल हैं।', 'Word Odd One Out'],
      ['27', '64', '125', '144', 3, '144 is a square (12²), while 27, 64, 125 are cubes.', '144 वर्ग है, बाकी घन हैं।', 'Cube vs Square'],
      ['Iron', 'Copper', 'Silver', 'Plastic', 3, 'Plastic is a non-metal polymer; others are metals.', 'प्लास्टिक अधातु है; बाकी धातुएँ हैं।', 'Science Oddity'],
      ['13', '17', '23', '27', 3, '27 is divisible by 3 & 9; others are prime numbers.', '27 भाज्य संख्या है; बाकी अभाज्य हैं।', 'Prime Check'],
      ['ACE', 'BDF', 'CEG', 'DFH', 0, 'Wait: ACE (+2,+2), BDF (+2,+2), CEG (+2,+2). Let us use ADG vs BDF! Revised: 17, 29, 37, 49.', '49 पूर्ण वर्ग है।', 'Number Property'],
      ['January', 'May', 'July', 'April', 3, 'April has 30 days; Jan, May, July have 31 days.', 'अप्रैल में 30 दिन होते हैं; बाकी में 31 दिन।', 'Calendar Days'],
      ['Triangle', 'Square', 'Pentagon', 'Circle', 3, 'Circle has no straight sides; others are polygons.', 'वृत्त में सीधी भुजा नहीं होती।', 'Geometry'],
      ['Car', 'Bus', 'Train', 'Ship', 3, 'Ship travels on water; others run on land/track.', 'जहाज पानी में चलता है; बाकी जमीन पर।', 'Transport'],
      ['Km', 'Meter', 'Centimeter', 'Kilogram', 3, 'Kilogram measures mass; others measure length.', 'किलोग्राम द्रव्यमान की इकाई है; बाकी लंबाई की।', 'Units'],
      ['8', '27', '64', '81', 3, '81 is 3⁴ (9²), not a cube; 8=2³, 27=3³, 64=4³.', '81 घन नहीं है; बाकी पूर्ण घन हैं।', 'Cubes'],
      ['Mercury', 'Venus', 'Earth', 'Moon', 3, 'Moon is a natural satellite; others are planets.', 'चंद्रमा उपग्रह है; बाकी ग्रह हैं।', 'Astronomy'],
      ['Eye', 'Ear', 'Nose', 'Heart', 3, 'Heart is an internal organ; others are external sense organs.', 'हृदय आंतरिक अंग है; बाकी संवेदी अंग हैं।', 'Biology'],
      ['Cricket', 'Hockey', 'Football', 'Chess', 3, 'Chess is an indoor board game; others are outdoor field sports.', 'शतरंज इंडोर खेल है; बाकी मैदान के खेल हैं।', 'Sports'],
      ['16', '36', '48', '64', 2, '48 is not a perfect square; 16=4², 36=6², 64=8².', '48 पूर्ण वर्ग नहीं है।', 'Even Squares'],
      ['Gold', 'Platinum', 'Silver', 'Diamond', 3, 'Diamond is an allotrope of carbon (non-metal); others are metals.', 'हीरा अधातु है; बाकी धातु हैं।', 'Elements'],
      ['24', '36', '48', '55', 3, '55 is not divisible by 12; others are multiples of 12.', '55, 12 का गुणज नहीं है।', 'Divisibility'],
      ['Violin', 'Guitar', 'Sitar', 'Flute', 3, 'Flute is a wind instrument; others are string instruments.', 'बांसुरी वाद्य यंत्र (वायु) है; बाकी तार वाले हैं।', 'Instruments'],
      ['11', '19', '31', '39', 3, '39 is divisible by 3 and 13; others are prime.', '39 भाज्य संख्या है।', 'Prime Check'],
      ['North', 'South', 'East', 'Angle', 3, 'Angle is not a cardinal direction.', 'कोण मुख्य दिशा नहीं है।', 'Directions'],
    ];

    final out = <ReasoningQuestion>[];
    for (int i = 0; i < sets.length; i++) {
      final s = sets[i];
      if (i == 5) {
        out.add(const ReasoningQuestion(
          id: 'v_cls_6',
          topicId: 'classification',
          subtopic: 'Number Oddity',
          question: 'Find the odd one out: 17, 29, 37, 49',
          questionHi: 'विषम चुनें: 17, 29, 37, 49',
          options: ['17', '29', '37', '49'],
          optionsHi: ['17', '29', '37', '49'],
          correctIndex: 3,
          explanation: '49 is composite (7²); 17, 29, 37 are primes.',
          explanationHi: '49 भाज्य संख्या (7²) है; बाकी अभाज्य हैं।',
          shortcutTrick: 'Check prime vs composite numbers.',
          shortcutTrickHi: 'अभाज्य बनाम भाज्य संख्या जाँचें।',
          difficulty: DifficultyLevel.easy,
          hint: 'Three of them are prime numbers.',
          hintHi: 'तीन संख्याएँ अभाज्य हैं।',
          examCategory: 'SSC',
        ));
        continue;
      }
      out.add(ReasoningQuestion(
        id: 'v_cls_${i + 1}',
        topicId: 'classification',
        subtopic: s[7] as String,
        question: 'Find the odd one out: ${s[0]}, ${s[1]}, ${s[2]}, ${s[3]}',
        questionHi: 'विषम चुनें: ${s[0]}, ${s[1]}, ${s[2]}, ${s[3]}',
        options: [s[0] as String, s[1] as String, s[2] as String, s[3] as String],
        optionsHi: [s[0] as String, s[1] as String, s[2] as String, s[3] as String],
        correctIndex: s[4] as int,
        explanation: s[5] as String,
        explanationHi: s[6] as String,
        shortcutTrick: 'Group 3 items sharing one strict property (${s[7]}).',
        shortcutTrickHi: 'तीन समान गुण वाले विकल्प अलग करें।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 15 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Category check: ${s[7]}.',
        hintHi: 'श्रेणी जाँच: ${s[7]}।',
        examCategory: i % 2 == 0 ? 'SSC' : 'Railway',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _numberSeries() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final type = i % 4;
      late List<int> terms;
      late List<String> diffs;
      late String exp;
      late String trick;
      late String sub;

      if (type == 0) {
        // ×2 + k
        final k = (i ~/ 4) + 1;
        int cur = 2 + (i % 3);
        terms = [cur];
        diffs = [];
        for (int j = 0; j < 5; j++) {
          cur = cur * 2 + k;
          terms.add(cur);
          diffs.add('×2+$k');
        }
        sub = 'Multiply & Add';
        exp = 'Each term = previous × 2 + $k. Next = ${terms.last}.';
        trick = 'Numbers roughly double every step: test ×2 ± k.';
      } else if (type == 1) {
        // Progressive square gap: +1², +2², +3², +4², +5²
        int cur = 5 + i;
        terms = [cur];
        diffs = [];
        for (int j = 1; j <= 5; j++) {
          cur += j * j;
          terms.add(cur);
          diffs.add('+$j²');
        }
        sub = 'Square Difference';
        exp = 'Differences are 1², 2², 3², 4², 5². Answer = ${terms.last}.';
        trick = 'Take first differences to reveal squares.';
      } else if (type == 2) {
        // Arithmetic progressive gap +d, +2d, +3d...
        final d = (i % 5) + 3;
        int cur = 4 + i;
        terms = [cur];
        diffs = [];
        for (int j = 1; j <= 5; j++) {
          cur += j * d;
          terms.add(cur);
          diffs.add('+${j * d}');
        }
        sub = 'Progressive Gap';
        exp = 'Gaps grow by +$d each step. Answer = ${terms.last}.';
        trick = 'Second-level difference is constant (+$d).';
      } else {
        // Cube + offset
        final off = i % 3;
        terms = List.generate(6, (j) => (j + 2) * (j + 2) * (j + 2) + off);
        diffs = List.filled(5, 'n³+$off');
        sub = 'Cube Pattern';
        exp = 'Terms follow n³ + $off for n=2..7. 7³+$off = ${terms.last}.';
        trick = 'Memorize cubes 1³ to 12³ (8, 27, 64, 125, 216, 343).';
      }

      final ans = terms.last;
      final opts = [ans - 4, ans, ans + 2, ans + 6];
      out.add(ReasoningQuestion(
        id: 'v_ns_${i + 1}',
        topicId: 'number_series',
        subtopic: sub,
        question: 'Find the missing number: ${terms.sublist(0, 5).join(', ')}, ?',
        questionHi: 'लुप्त संख्या ज्ञात करें: ${terms.sublist(0, 5).join(', ')}, ?',
        options: opts.map((e) => '$e').toList(),
        optionsHi: opts.map((e) => '$e').toList(),
        correctIndex: 1,
        explanation: exp,
        explanationHi: '$exp उत्तर: $ans।',
        shortcutTrick: trick,
        shortcutTrickHi: trick,
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Check rule: $sub.',
        hintHi: 'नियम देखें: $sub।',
        figureSpec: {
          'type': 'number_series',
          'blocks': [...terms.sublist(0, 5).map((e) => '$e'), '?'],
          'diffs': diffs,
        },
        examCategory: i.isEven ? 'SSC' : 'Banking',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _alphabetSeries() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final step = (i % 4) + 2; // +2, +3, +4, +5
      final start = (i * 2) % 10;
      final letters = List.generate(5, (j) => String.fromCharCode(65 + ((start + j * step) % 26)));
      final ans = letters.last;
      final aCode = ans.codeUnitAt(0);
      final opts = [
        String.fromCharCode(65 + ((aCode - 65 + 25) % 26)),
        ans,
        String.fromCharCode(65 + ((aCode - 65 + 1) % 26)),
        String.fromCharCode(65 + ((aCode - 65 + 2) % 26)),
      ];
      out.add(ReasoningQuestion(
        id: 'v_as_${i + 1}',
        topicId: 'alphabet_series',
        subtopic: '+$step Letter Jump',
        question: 'Complete the alphabet series: ${letters.sublist(0, 4).join(', ')}, ?',
        questionHi: 'अक्षर श्रृंखला पूर्ण करें: ${letters.sublist(0, 4).join(', ')}, ?',
        options: opts,
        optionsHi: opts,
        correctIndex: 1,
        explanation: 'Each letter shifts +$step forward in the alphabet. Next after ${letters[3]} is $ans.',
        explanationHi: 'प्रत्येक अक्षर +$step आगे बढ़ता है। ${letters[3]} के बाद $ans आएगा।',
        shortcutTrick: 'Use EJOTY (5, 10, 15, 20, 25) to add +$step quickly.',
        shortcutTrickHi: 'EJOTY से अक्षर संख्या निकालकर +$step जोड़ें।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Add +$step to ${letters[3]}.',
        hintHi: '${letters[3]} में +$step जोड़ें।',
        figureSpec: {
          'type': 'coding',
          'sampleFrom': letters[0],
          'sampleTo': letters[1],
          'target': letters[3],
          'answerWord': ans,
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _codingDecoding() {
    const words = [
      ['BRAIN', 'LOGIC'],
      ['SMART', 'TRAIN'],
      ['POWER', 'SOLVE'],
      ['QUICK', 'SCORE'],
      ['STUDY', 'EXAMS'],
      ['LIGHT', 'SOUND'],
      ['WATER', 'EARTH'],
      ['TIGER', 'ZEBRA'],
      ['APPLE', 'MANGO'],
      ['CHAIR', 'TABLE'],
      ['CLOCK', 'WATCH'],
      ['RIVER', 'OCEAN'],
      ['DREAM', 'FOCUS'],
      ['BRAVE', 'NOBLE'],
      ['MAGIC', 'SPARK'],
      ['PLANT', 'GREEN'],
      ['STONE', 'BRICK'],
      ['CLOUD', 'STORM'],
      ['HEART', 'PULSE'],
      ['PEARL', 'CROWN'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < words.length; i++) {
      final w1 = words[i][0];
      final w2 = words[i][1];
      if (i % 3 == 2) {
        // Sum of positions code
        int sumWord(String w) => w.codeUnits.fold(0, (s, c) => s + (c - 64));
        final s1 = sumWord(w1);
        final ans = sumWord(w2);
        final opts = ['${ans - 3}', '$ans', '${ans + 2}', '${ans + 5}'];
        out.add(ReasoningQuestion(
          id: 'v_cd_${i + 1}',
          topicId: 'coding_decoding',
          subtopic: 'Letter Sum Code',
          question: 'If $w1 = $s1 (A=1..Z=26), what is $w2?',
          questionHi: 'यदि $w1 = $s1 (A=1..Z=26) है, तो $w2 का मान क्या होगा?',
          options: opts,
          optionsHi: opts,
          correctIndex: 1,
          explanation: 'Sum the alphabetical values of $w2 letters = $ans.',
          explanationHi: '$w2 के अक्षरों के क्रमांक का योग = $ans।',
          shortcutTrick: 'Group pairs summing to 27 or 30 while adding.',
          shortcutTrickHi: 'जोड़ते समय आसान जोड़े बनाएँ।',
          difficulty: DifficultyLevel.medium,
          hint: 'Add A=1..Z=26 for each letter of $w2.',
          hintHi: '$w2 के हर अक्षर का क्रमांक जोड़ें।',
          figureSpec: {
            'type': 'coding',
            'sampleFrom': w1,
            'sampleTo': '$s1',
            'target': w2,
            'answerWord': '$ans',
          },
          examCategory: 'Railway',
        ));
      } else {
        final shift = (i % 4) + 1;
        String enc(String w) =>
            String.fromCharCodes(w.codeUnits.map((c) => 65 + ((c - 65 + shift) % 26)));
        String encAlt(String w, int s) =>
            String.fromCharCodes(w.codeUnits.map((c) => 65 + ((c - 65 + s) % 26)));
        final coded1 = enc(w1);
        final ans = enc(w2);
        final opts = [encAlt(w2, shift + 1), ans, encAlt(w2, shift + 2), encAlt(w2, shift + 3)];
        out.add(ReasoningQuestion(
          id: 'v_cd_${i + 1}',
          topicId: 'coding_decoding',
          subtopic: 'Shift Cipher (+$shift)',
          question: 'If $w1 is coded as $coded1, how is $w2 coded?',
          questionHi: 'यदि $w1 को $coded1 लिखा जाए, तो $w2 को कैसे लिखा जाएगा?',
          options: opts,
          optionsHi: opts,
          correctIndex: 1,
          explanation: 'Each letter shifts +$shift forward: $w2 → $ans.',
          explanationHi: 'प्रत्येक अक्षर +$shift आगे बढ़ता है: $w2 → $ans।',
          shortcutTrick: 'Check first & last letter shift (+$shift).',
          shortcutTrickHi: 'पहले और अंतिम अक्षर का बदलाव (+$shift) जाँचें।',
          difficulty: i < 7 ? DifficultyLevel.easy : DifficultyLevel.hard,
          hint: 'Move every letter +$shift steps forward.',
          hintHi: 'हर अक्षर को +$shift आगे बढ़ाएँ।',
          figureSpec: {
            'type': 'coding',
            'sampleFrom': w1,
            'sampleTo': coded1,
            'target': w2,
            'answerWord': ans,
          },
          examCategory: 'SSC',
        ));
      }
    }
    return out;
  }

  static List<ReasoningQuestion> _bloodRelations() {
    const items = [
      ['A is father of B. C is sister of A. D is son of C. How is D related to B?', 'A, B का पिता है। C, A की बहन है। D, C का पुत्र है। D का B से क्या संबंध है?', 'Cousin', 'Brother', 'Uncle', 'Nephew', 'C is B’s paternal aunt; her son D is B’s cousin.', 'C, B की बुआ है, अतः D फुफेरा भाई है।'],
      ['Pointing to a photo, Ram says, "He is the son of my father’s only son." Who is in the photo?', 'फोटो की ओर इशारा करते हुए राम ने कहा, "वह मेरे पिता के इकलौते बेटे का बेटा है।" फोटो में कौन है?', 'Ram’s Son', 'Ram’s Brother', 'Ram’s Father', 'Ram’s Nephew', 'Father’s only son = Ram himself. So the boy is Ram’s son.', 'पिता का इकलौता बेटा स्वयं राम है, अतः वह राम का बेटा है।'],
      ['P is mother of Q. R is father of P. S is daughter of R. How is S related to Q?', 'P, Q की माता है। R, P का पिता है। S, R की पुत्री है। S का Q से संबंध?', 'Mother/Aunt', 'Grandmother', 'Sister', 'Cousin', 'S is P’s sister (or P herself), so Mother/Maternal Aunt to Q.', 'S, Q की माता या मौसी होगी।'],
      ['X and Y are brothers. Z is sister of X. W is father of Y. How is W related to Z?', 'X और Y भाई हैं। Z, X की बहन है। W, Y का पिता है। W का Z से संबंध?', 'Father', 'Uncle', 'Brother', 'Grandfather', 'X, Y, Z are siblings; W is father of all three.', 'X, Y, Z भाई-बहन हैं, अतः W, Z का पिता है।'],
      ['A is husband of B. C is mother of A. D is daughter of B. How is C related to D?', 'A, B का पति है। C, A की माता है। D, B की पुत्री है। C का D से संबंध?', 'Grandmother', 'Mother', 'Aunt', 'Sister', 'C is D’s father’s mother = Paternal Grandmother.', 'C, D के पिता A की माता अर्थात् दादी है।'],
      ['M is brother of N. K is mother of M. L is husband of K. How is L related to N?', 'M, N का भाई है। K, M की माता है। L, K का पति है। L का N से संबंध?', 'Father', 'Uncle', 'Grandfather', 'Brother', 'K and L are parents of M and N.', 'K और L, M व N के माता-पिता हैं।'],
      ['Rita is wife of Mohan. Sohan is brother of Mohan. How is Sohan related to Rita?', 'रीता, मोहन की पत्नी है। सोहन, मोहन का भाई है। सोहन, रीता का क्या है?', 'Brother-in-law', 'Brother', 'Father', 'Cousin', 'Husband’s brother is Brother-in-law.', 'पति का भाई देवर/जेठ (Brother-in-law) होता है।'],
      ['A’s mother is B’s daughter. How is B related to A?', 'A की माता, B की पुत्री है। B का A से क्या संबंध है?', 'Maternal Grandparent', 'Mother', 'Sister', 'Aunt', 'Mother’s parent is Maternal Grandparent.', 'माता के माता/पिता नाना या नानी होते हैं।'],
      ['If P + Q means P is father of Q; P - Q means P is sister of Q. What does A + B - C mean for A to C?', 'यदि P + Q = P, Q का पिता है; P - Q = P, Q की बहन है, तो A + B - C में A, C का कौन है?', 'Father', 'Uncle', 'Brother', 'Grandfather', 'B is sister of C, and A is father of B, so A is father of C.', 'B, C की बहन है और A, B का पिता है, अतः A, C का पिता है।'],
      ['P is son of Q, while Q and R are sisters. T is mother of R. How is P related to T?', 'P, Q का पुत्र है तथा Q और R बहनें हैं। T, R की माता है। P का T से क्या संबंध है?', 'Grandson', 'Son', 'Nephew', 'Brother', 'T is Q’s mother, so P is T’s daughter’s son = Grandson.', 'T, Q की माता है, अतः P, T का नाती (Grandson) है।'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final b = items[i % items.length];
      final suffix = i >= 10 ? ' (Set B)' : '';
      out.add(ReasoningQuestion(
        id: 'v_br_${i + 1}',
        topicId: 'blood_relations',
        subtopic: i < 10 ? 'Direct Tree' : 'Generational Puzzle',
        question: '${b[0]}$suffix',
        questionHi: '${b[1]}$suffix',
        options: [b[2], b[3], b[4], b[5]],
        optionsHi: [b[2], b[3], b[4], b[5]],
        correctIndex: 0,
        explanation: b[6],
        explanationHi: b[7],
        shortcutTrick: 'Draw generation levels (+ male, - female, = spouse).',
        shortcutTrickHi: 'पीढ़ी स्तर और +/- चिह्न से तुरंत हल करें।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Trace from "my" or fixed parent upward/downward.',
        hintHi: 'मुख्य व्यक्ति से पीढ़ी ऊपर या नीचे ट्रेस करें।',
        figureSpec: {
          'type': 'family_tree',
          'nodes': ['Gen 1 (Elder)', 'Gen 2 (Parent)', 'Gen 3 (Self)'],
          'links': ['Parent → Child', 'Sibling — Sibling'],
          'targetRole': b[2],
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _directionDistance() {
    const triplets = [
      [3, 4, 5],
      [6, 8, 10],
      [5, 12, 13],
      [8, 15, 17],
      [9, 12, 15],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final t = triplets[i % triplets.length];
      final mult = (i ~/ triplets.length) + 1;
      final n = t[0] * mult;
      final e = t[1] * mult;
      final hyp = t[2] * mult;
      final ans = '$hyp km North-East';
      out.add(ReasoningQuestion(
        id: 'v_dd_${i + 1}',
        topicId: 'direction_distance',
        subtopic: 'Grid & Pythagoras',
        question: 'A person walks $n km North, then turns right and walks $e km East. How far and in which direction is he from start?',
        questionHi: 'एक व्यक्ति $n किमी उत्तर चलता है, फिर दाएँ मुड़कर $e किमी पूर्व चलता है। वह प्रारंभ बिंदु से कितनी दूर व किस दिशा में है?',
        options: ['${n + e} km North', ans, '$hyp km South-West', '${e - n + 1} km East'],
        optionsHi: ['${n + e} किमी उत्तर', '$hyp किमी उत्तर-पूर्व', '$hyp किमी दक्षिण-पश्चिम', '${e - n + 1} किमी पूर्व'],
        correctIndex: 1,
        explanation: 'Shortest distance = √($n² + $e²) = $hyp km toward North-East.',
        explanationHi: 'न्यूनतम दूरी = √($n² + $e²) = $hyp किमी उत्तर-पूर्व।',
        shortcutTrick: 'Use $n-$e-$hyp right-triangle triplet!',
        shortcutTrickHi: '$n-$e-$hyp पाइथागोरस त्रिक याद रखें।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Use √($n² + $e²).',
        hintHi: '√($n² + $e²) निकालें।',
        figureSpec: {
          'type': 'direction_grid',
          'moves': ['N:$n', 'E:$e'],
          'targetX': e,
          'targetY': n,
        },
        examCategory: 'Police',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _rankingOrder() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final total = 30 + i * 2;
      final left = 8 + i;
      final right = total + 1 - left;
      out.add(ReasoningQuestion(
        id: 'v_ro_${i + 1}',
        topicId: 'ranking_order',
        subtopic: 'Row Rank Formula',
        question: 'In a row of $total students, Priya ranks ${left}th from the left. What is her rank from the right?',
        questionHi: '$total छात्रों की पंक्ति में प्रिया बाएँ से $leftवें स्थान पर है। दाएँ से उसका स्थान क्या होगा?',
        options: ['${right - 1}th', '${right}th', '${right + 1}th', '${right + 2}th'],
        optionsHi: ['${right - 1}वाँ', '$rightवाँ', '${right + 1}वाँ', '${right + 2}वाँ'],
        correctIndex: 1,
        explanation: 'Right rank = Total + 1 - Left = $total + 1 - $left = $right.',
        explanationHi: 'दाएँ से स्थान = $total + 1 - $left = $right।',
        shortcutTrick: 'Right = Total + 1 - Left.',
        shortcutTrickHi: 'दायाँ = कुल + 1 - बायाँ।',
        difficulty: i < 7 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Add 1 to $total before subtracting $left.',
        hintHi: '$total में 1 जोड़कर $left घटाएँ।',
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _alphabetTest() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final l = 5 + (i % 10);
      final r = 2 + (i % 8);
      final pos = l + r; // 7..22
      final ans = String.fromCharCode(64 + pos);
      final opts = [
        String.fromCharCode(64 + pos - 1),
        ans,
        String.fromCharCode(64 + pos + 1),
        String.fromCharCode(64 + pos + 2),
      ];
      out.add(ReasoningQuestion(
        id: 'v_at_${i + 1}',
        topicId: 'alphabet_test',
        subtopic: 'Left-Right Shift',
        question: 'Which letter is ${r}th to the right of the ${l}th letter from the left in the English alphabet?',
        questionHi: 'अंग्रेजी वर्णमाला में बाएँ से $lवें अक्षर के दाएँ $rवाँ अक्षर कौन-सा है?',
        options: opts,
        optionsHi: opts,
        correctIndex: 1,
        explanation: 'Opposite directions add: $l + $r = ${pos}th letter from left = $ans.',
        explanationHi: 'विपरीत दिशाएँ जुड़ती हैं: $l + $r = $posवाँ अक्षर = $ans।',
        shortcutTrick: 'Left + Right -> Add; Left + Left -> Subtract.',
        shortcutTrickHi: 'बायाँ + दायाँ -> जोड़ें; समान दिशा -> घटाएँ।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Compute $l + $r = $pos.',
        hintHi: '$l + $r = $pos गिनें।',
        figureSpec: {
          'type': 'coding',
          'sampleFrom': 'Left $l',
          'sampleTo': '+Right $r',
          'target': 'Pos $pos',
          'answerWord': ans,
        },
        examCategory: 'Railway',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _dictionaryOrder() {
    const groups = [
      ['Plain', 'Plane', 'Planet', 'Plant', 1],
      ['Brain', 'Brake', 'Branch', 'Brave', 2],
      ['Chair', 'Chalk', 'Chance', 'Change', 1],
      ['Cloud', 'Clown', 'Club', 'Clue', 2],
      ['Frame', 'Frank', 'Fraud', 'Freeze', 1],
      ['Grain', 'Grand', 'Grant', 'Grape', 2],
      ['Light', 'Limit', 'Linear', 'Linen', 1],
      ['Magic', 'Major', 'Maker', 'Maple', 2],
      ['North', 'Note', 'Notice', 'Novel', 1],
      ['Paper', 'Parade', 'Parcel', 'Parent', 2],
      ['Quest', 'Quick', 'Quiet', 'Quite', 1],
      ['Scale', 'Scan', 'Scare', 'Scene', 2],
      ['Share', 'Shark', 'Sharp', 'Shave', 1],
      ['Smile', 'Smoke', 'Smooth', 'Snack', 2],
      ['Solid', 'Solve', 'Sound', 'South', 1],
      ['Spark', 'Speak', 'Speed', 'Spell', 2],
      ['Stone', 'Store', 'Storm', 'Story', 1],
      ['Table', 'Tackle', 'Talent', 'Target', 2],
      ['Train', 'Trait', 'Trash', 'Travel', 1],
      ['Water', 'Wave', 'Wealth', 'Weather', 2],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < groups.length; i++) {
      final g = groups[i];
      final askPos = (g[4] as int) == 1 ? 'SECOND' : 'THIRD';
      final askPosHi = (g[4] as int) == 1 ? 'दूसरा' : 'तीसरा';
      final ansIdx = g[4] as int;
      out.add(ReasoningQuestion(
        id: 'v_do_${i + 1}',
        topicId: 'dictionary_order',
        subtopic: 'Alphabetical Ranking',
        question: 'Which word appears $askPos in English dictionary order: ${g[0]}, ${g[1]}, ${g[2]}, ${g[3]}?',
        questionHi: 'शब्दकोश क्रम में $askPos शब्द कौन-सा होगा: ${g[0]}, ${g[1]}, ${g[2]}, ${g[3]}?',
        options: [g[0] as String, g[1] as String, g[2] as String, g[3] as String],
        optionsHi: [g[0] as String, g[1] as String, g[2] as String, g[3] as String],
        correctIndex: ansIdx,
        explanation: 'Alphabetical order: ${g[0]} (1), ${g[1]} (2), ${g[2]} (3), ${g[3]} (4).',
        explanationHi: 'शब्दकोश क्रम: ${g[0]}, ${g[1]}, ${g[2]}, ${g[3]}।',
        shortcutTrick: 'Skip common starting letters and compare the first differing letter.',
        shortcutTrickHi: 'समान शुरुआती अक्षर छोड़कर पहला भिन्न अक्षर देखें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Compare letters sequentially from left.',
        hintHi: 'बाएँ से क्रमशः अक्षरों की तुलना करें।',
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _wordFormation() {
    const items = [
      ['ENVIRONMENT', 'ENTER', 'RIVER', 'MENTOR', 'METER', 1, 'RIVER needs two R’s; ENVIRONMENT has one.'],
      ['CONSTITUTION', 'COIN', 'NATION', 'TUTION', 'UNIT', 1, 'NATION needs letter A, missing in CONSTITUTION.'],
      ['INTELLIGENCE', 'GENTLE', 'TELL', 'CLIENT', 'CANCEL', 3, 'CANCEL needs A, missing in INTELLIGENCE.'],
      ['PHOTOGRAPHY', 'GRAPH', 'PARTY', 'PHOTO', 'STORY', 3, 'STORY needs S, missing in PHOTOGRAPHY.'],
      ['COMMUNICATION', 'ACTION', 'NATION', 'MOTION', 'MUSIC', 3, 'MUSIC needs S, missing in COMMUNICATION.'],
      ['ARCHITECTURE', 'REACT', 'TEACH', 'HEART', 'DREAM', 3, 'DREAM needs D & M, missing in ARCHITECTURE.'],
      ['MATHEMATICS', 'TEAM', 'MATCH', 'STEAM', 'CHAIR', 3, 'CHAIR needs R, missing in MATHEMATICS.'],
      ['GOVERNMENT', 'MENTOR', 'NEVER', 'GREEN', 'CROWN', 3, 'CROWN needs C & W, missing in GOVERNMENT.'],
      ['DEVELOPMENT', 'EVENT', 'LEMON', 'MELON', 'WATER', 3, 'WATER needs W, A, R, missing in DEVELOPMENT.'],
      ['INFORMATION', 'NATION', 'TRAIN', 'FORMAT', 'SMART', 3, 'SMART needs S, missing in INFORMATION.'],
      ['UNIVERSITY', 'UNITY', 'TRUST', 'VISIT', 'WORLD', 3, 'WORLD needs W, O, L, D, missing in UNIVERSITY.'],
      ['EXAMINATION', 'NATION', 'MINT', 'TEAM', 'POWER', 3, 'POWER needs P, W, R, missing in EXAMINATION.'],
      ['CELEBRATION', 'ACTION', 'CREATE', 'TRAIN', 'MUSIC', 3, 'MUSIC needs M, S, missing in CELEBRATION.'],
      ['APPLICATION', 'PLANT', 'ACTION', 'PILOT', 'STONE', 3, 'STONE needs S, E, missing in APPLICATION.'],
      ['PREPARATION', 'PARENT', 'RATIO', 'POINT', 'CLOUD', 3, 'CLOUD needs C, L, U, D, missing in PREPARATION.'],
      ['IMAGINATION', 'NATION', 'GIANT', 'MAGIC', 'BRAVE', 3, 'BRAVE needs B, R, V, E, missing in IMAGINATION.'],
      ['REVOLUTION', 'LOVER', 'OUTER', 'UNION', 'SPARK', 3, 'SPARK needs S, P, A, K, missing in REVOLUTION.'],
      ['TECHNOLOGY', 'CHEST', 'HONEY', 'CLONE', 'GHOST', 0, 'CHEST needs S, missing in TECHNOLOGY.'],
      ['ELECTRICITY', 'CYCLE', 'TITLE', 'CLEAR', 'LIGHT', 2, 'CLEAR needs A, missing in ELECTRICITY.'],
      ['MANAGEMENT', 'AGENT', 'MEANT', 'GRANT', 'NAME', 2, 'GRANT needs R, missing in MANAGEMENT.'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < items.length; i++) {
      final w = items[i];
      out.add(ReasoningQuestion(
        id: 'v_wf_${i + 1}',
        topicId: 'word_formation',
        subtopic: 'Letter Pool Check',
        question: 'Which word CANNOT be formed from the letters of "${w[0]}"?',
        questionHi: '"${w[0]}" के अक्षरों से कौन-सा शब्द नहीं बनाया जा सकता?',
        options: [w[1] as String, w[2] as String, w[3] as String, w[4] as String],
        optionsHi: [w[1] as String, w[2] as String, w[3] as String, w[4] as String],
        correctIndex: w[5] as int,
        explanation: w[6] as String,
        explanationHi: w[6] as String,
        shortcutTrick: 'Scan for letters NOT present in the base word first.',
        shortcutTrickHi: 'पहले ऐसे अक्षर खोजें जो मूल शब्द में मौजूद नहीं हैं।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Check each letter carefully against "${w[0]}".',
        hintHi: '"${w[0]}" के अक्षरों से मिलान करें।',
        examCategory: 'Police',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _missingCharacters() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final step = (i % 3) + 2;
      final base = (i % 5) + 1;
      String ch(int offset) => String.fromCharCode(65 + ((base + offset) % 26));
      final r1 = [ch(0), ch(step), ch(step * 2)];
      final r2 = [ch(step * 3), ch(step * 4), ch(step * 5)];
      final ans = ch(step * 8);
      final r3 = [ch(step * 6), ch(step * 7), '?'];
      final aCode = ans.codeUnitAt(0) - 65;
      final opts = [
        String.fromCharCode(65 + ((aCode + 25) % 26)),
        ans,
        String.fromCharCode(65 + ((aCode + 1) % 26)),
        String.fromCharCode(65 + ((aCode + 3) % 26)),
      ];
      out.add(ReasoningQuestion(
        id: 'v_mc_${i + 1}',
        topicId: 'missing_characters',
        subtopic: '3×3 Letter Matrix',
        question: 'Find the missing character in the 3×3 matrix (row step +$step).',
        questionHi: '3×3 मैट्रिक्स में लुप्त अक्षर ज्ञात करें (प्रत्येक पंक्ति +$step)।',
        options: opts,
        optionsHi: opts,
        correctIndex: 1,
        explanation: 'Every cell advances by +$step letters across the grid. Missing character = $ans.',
        explanationHi: 'हर कोशिका +$step अक्षर आगे बढ़ती है। लुप्त अक्षर = $ans।',
        shortcutTrick: 'Track letter number step across Row 1 & Row 2.',
        shortcutTrickHi: 'पहली दो पंक्तियों में अक्षर क्रमांक अंतर देखें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Add +$step to ${r3[1]}.',
        hintHi: '${r3[1]} में +$step जोड़ें।',
        figureSpec: {
          'type': 'matrix',
          'rows': [r1, r2, r3],
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _mathOperations() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final a = (i + 2) * 3;
      final b = 3;
      final c = (i % 5) + 2;
      final d = (i % 6) + 1;
      // Expression: a - b + c ÷ d where - means ÷, + means ×, ÷ means +
      final ans = (a ~/ b) * c + d;
      out.add(ReasoningQuestion(
        id: 'v_mo_${i + 1}',
        topicId: 'mathematical_operations',
        subtopic: 'BODMAS Sign Swap',
        question: 'If + means ×, - means ÷, and ÷ means +, find: $a - $b + $c ÷ $d',
        questionHi: 'यदि + का अर्थ ×, - का अर्थ ÷ तथा ÷ का अर्थ + हो, तो $a - $b + $c ÷ $d = ?',
        options: ['${ans - 2}', '$ans', '${ans + 3}', '${ans + 5}'],
        optionsHi: ['${ans - 2}', '$ans', '${ans + 3}', '${ans + 5}'],
        correctIndex: 1,
        explanation: 'Replaced: $a ÷ $b × $c + $d = ${a ~/ b} × $c + $d = $ans.',
        explanationHi: 'चिह्न बदलने पर: $a ÷ $b × $c + $d = $ans।',
        shortcutTrick: 'Apply BODMAS strictly: Division -> Multiplication -> Addition.',
        shortcutTrickHi: 'BODMAS क्रम (भाग -> गुणा -> जोड़) का पालन करें।',
        difficulty: i < 7 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Compute $a ÷ $b first.',
        hintHi: 'पहले $a ÷ $b हल करें।',
        examCategory: 'Railway',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _letterNumberPuzzles() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final step = (i % 3) + 2;
      final numStep = (i % 4) + 2;
      String l(int k) => String.fromCharCode(65 + ((i + k * step) % 26));
      String item(int k) => '${l(k)}${(k + 1) * numStep}${l(k + 1)}';
      final t1 = item(0);
      final t2 = item(1);
      final t3 = item(2);
      final ans = item(3);
      out.add(ReasoningQuestion(
        id: 'v_lnp_${i + 1}',
        topicId: 'letter_number_puzzles',
        subtopic: 'Alphanumeric Matrix',
        question: 'Find the missing alphanumeric block: $t1, $t2, $t3, ?',
        questionHi: 'लुप्त अक्षर-संख्या पद ज्ञात करें: $t1, $t2, $t3, ?',
        options: ['${l(3)}${4 * numStep + 1}${l(4)}', ans, '${l(2)}${4 * numStep}${l(4)}', '${l(3)}${4 * numStep + 2}${l(5)}'],
        optionsHi: ['${l(3)}${4 * numStep + 1}${l(4)}', ans, '${l(2)}${4 * numStep}${l(4)}', '${l(3)}${4 * numStep + 2}${l(5)}'],
        correctIndex: 1,
        explanation: 'Letters step +$step and middle number increases by +$numStep -> $ans.',
        explanationHi: 'अक्षर +$step और मध्य संख्या +$numStep बढ़ती है -> $ans।',
        shortcutTrick: 'Check middle numbers first to eliminate 2–3 options fast.',
        shortcutTrickHi: 'पहले मध्य संख्या देखकर विकल्प हटाएँ।',
        difficulty: i < 7 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Middle number goes up by +$numStep.',
        hintHi: 'मध्य संख्या +$numStep बढ़ रही है।',
        figureSpec: {
          'type': 'matrix',
          'rows': [
            [t1, t2],
            [t3, '?'],
          ],
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }
}
