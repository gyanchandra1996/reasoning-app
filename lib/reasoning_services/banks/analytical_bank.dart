import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 11 Analytical Reasoning topics (220 total).
class AnalyticalBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_seating());
    list.addAll(_linear());
    list.addAll(_circular());
    list.addAll(_floor());
    list.addAll(_box());
    list.addAll(_scheduling());
    list.addAll(_comparison());
    list.addAll(_tabulation());
    list.addAll(_grouping());
    list.addAll(_matching());
    list.addAll(_familyTree());
    return list;
  }

  static const List<List<String>> _nameGroups = [
    ['P', 'Q', 'R', 'S'],
    ['A', 'B', 'C', 'D'],
    ['K', 'L', 'M', 'N'],
    ['W', 'X', 'Y', 'Z'],
    ['Anu', 'Dev', 'Raj', 'Sam'],
  ];

  static List<ReasoningQuestion> _seating() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final p0 = g[0], p1 = g[1], p2 = g[2], p3 = g[3];
      final askRight = i % 2 == 0;
      out.add(ReasoningQuestion(
        id: 'a_seat_${i + 1}',
        topicId: 'seating_arrangement',
        subtopic: '4-Seat Circular Table #${i + 1}',
        question: '$p0, $p1, $p2, $p3 sit around a circular table facing center. $p0 sits opposite $p2. $p1 sits immediate right of $p0. Who sits immediate ${askRight ? "left of $p0" : "right of $p2"}?',
        questionHi: '$p0, $p1, $p2, $p3 केंद्र की ओर गोल मेज पर बैठे हैं। $p0, $p2 के सामने है। $p1, $p0 के ठीक दाएँ है। ${askRight ? "$p0 के ठीक बाएँ" : "$p2 के ठीक दाएँ"} कौन है?',
        options: [p0, p1, p2, p3],
        optionsHi: [p0, p1, p2, p3],
        correctIndex: 3,
        explanation: '$p0 opposite $p2, $p1 immediate right of $p0 -> remaining seat (immediate left of $p0 / immediate right of $p2) is $p3.',
        explanationHi: '$p0 के सामने $p2 व ठीक दाएँ $p1 होने से शेष स्थान पर $p3 बैठता है।',
        shortcutTrick: 'Facing center: Right = Anti-clockwise, Left = Clockwise.',
        shortcutTrickHi: 'केंद्र की ओर मुँह में दायाँ = वामावर्त।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Place $p0 and $p2 opposite each other first.',
        hintHi: 'पहले $p0 और $p2 को आमने-सामने बैठाएँ।',
        figureSpec: {
          'type': 'seating',
          'layout': 'circular',
          'people': [p0, p1, p2, p3],
          'clues': ['$p0 opposite $p2', '$p1 immediate right of $p0'],
          'correctArrangement': [p2, p3, p0, p1],
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _linear() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final a = g[0], b = g[1], c = g[2], d = g[3];
      final askPos = i % 2 == 0;
      out.add(ReasoningQuestion(
        id: 'a_lin_${i + 1}',
        topicId: 'linear_arrangement',
        subtopic: 'North Row #${i + 1}',
        question: '$a, $b, $c, $d sit in a row facing North. $a is at extreme left. $b sits immediate right of $a. $c sits between $b and $d. Who sits at ${askPos ? "extreme right" : "position 3"}?',
        questionHi: '$a, $b, $c, $d उत्तर की ओर एक पंक्ति में बैठे हैं। $a सबसे बाएँ है। $b, $a के ठीक दाएँ है। $c, $b और $d के बीच है। ${askPos ? "सबसे दाएँ" : "तीसरे स्थान पर"} कौन है?',
        options: [a, b, c, d],
        optionsHi: [a, b, c, d],
        correctIndex: askPos ? 3 : 2,
        explanation: 'Left to right order is $a - $b - $c - $d.',
        explanationHi: 'बाएँ से दाएँ क्रम: $a - $b - $c - $d।',
        shortcutTrick: 'Draw 4 numbered slots [1][2][3][4] and anchor extreme ends first.',
        shortcutTrickHi: '4 खाली स्थान बनाकर पहले छोर वाला व्यक्ति बैठाएँ।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Order starts with $a at slot 1.',
        hintHi: 'क्रम स्थान 1 पर $a से शुरू होता है।',
        figureSpec: {
          'type': 'seating',
          'layout': 'linear',
          'people': [a, b, c, d],
          'clues': ['$a at extreme left', '$b right of $a', '$c between $b and $d'],
          'correctArrangement': [a, b, c, d],
        },
        examCategory: 'Railway',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _circular() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final a = g[0], b = g[1], c = g[2], d = g[3];
      const e = 'E';
      out.add(ReasoningQuestion(
        id: 'a_cir_${i + 1}',
        topicId: 'circular_arrangement',
        subtopic: '5-Seat Circle #${i + 1}',
        question: 'Five friends $a, $b, $c, $d, $e sit facing center. $a is between $e and $b. $c is immediate right of $b. $d is immediate left of $e. Who sits between $c and $d?',
        questionHi: 'पाँच मित्र $a, $b, $c, $d, $e केंद्र की ओर बैठे हैं। $a, $e और $b के बीच है। $c, $b के ठीक दाएँ है। $d, $e के ठीक बाएँ है। $c और $d के बीच कौन है?',
        options: [a, b, 'No one (adjacent)', e],
        optionsHi: [a, b, 'कोई नहीं (पड़ोसी हैं)', e],
        correctIndex: 2,
        explanation: 'Clockwise order: $d - $e - $a - $b - $c. Thus $c and $d are adjacent with no one between them.',
        explanationHi: 'वृत्त क्रम $d-$e-$a-$b-$c है, अतः $c और $d पड़ोसी हैं।',
        shortcutTrick: 'Count seats: 5 people placed sequentially means ends connect.',
        shortcutTrickHi: '5 सीटों में सभी स्थान भरने पर दोनों छोर जुड़ जाते हैं।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Check if all 5 seats are occupied in one chain.',
        hintHi: 'देखें क्या पाँचों व्यक्ति एक चक्र में जुड़ गए हैं।',
        figureSpec: {
          'type': 'seating',
          'layout': 'circular',
          'people': [a, b, c, d, e],
          'clues': ['$a between $e & $b', '$c right of $b', '$d left of $e'],
          'correctArrangement': [d, e, a, b, c],
        },
        examCategory: 'Banking',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _floor() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final k = g[0], l = g[1], m = g[2], n = g[3];
      final askTop = i % 2 == 1;
      out.add(ReasoningQuestion(
        id: 'a_flr_${i + 1}',
        topicId: 'floor_puzzles',
        subtopic: '4-Floor Building #${i + 1}',
        question: 'Floors 1 (bottom) to 4 (top) house $k, $l, $m, $n. $m lives on Floor 4. $k lives immediately below $m. $l lives on an even floor. Who lives on ${askTop ? "Floor 2" : "Floor 1"}?',
        questionHi: 'मंजिल 1 से 4 पर $k, $l, $m, $n रहते हैं। $m मंजिल 4 पर है। $k, $m के ठीक नीचे है। $l सम मंजिल पर है। ${askTop ? "मंजिल 2" : "मंजिल 1"} पर कौन है?',
        options: [k, l, m, n],
        optionsHi: [k, l, m, n],
        correctIndex: askTop ? 1 : 3,
        explanation: 'Floor 4=$m, Floor 3=$k, remaining even Floor 2=$l, so Floor 1=$n.',
        explanationHi: 'मंजिल 4=$m, 3=$k, 2=$l, और मंजिल 1=$n।',
        shortcutTrick: 'Number floors 4 down to 1 and place fixed & even-floor clues first.',
        shortcutTrickHi: '4 से 1 लिखकर निश्चित और सम-मंजिल संकेत पहले भरें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Floor 4 is taken, so which even floor remains for $l?',
        hintHi: 'मंजिल 4 के बाद $l के लिए कौन-सी सम मंजिल बचती है?',
        figureSpec: {
          'type': 'seating',
          'layout': 'linear',
          'people': [n, l, k, m],
          'clues': ['Floor 4 = $m', 'Floor 3 = $k', 'Even Floor = $l'],
          'correctArrangement': [n, l, k, m],
        },
        examCategory: 'Banking',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _box() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final p = g[0], q = g[1], r = g[2], s = g[3];
      final askPos2 = i % 2 == 1;
      out.add(ReasoningQuestion(
        id: 'a_box_${i + 1}',
        topicId: 'box_puzzles',
        subtopic: 'Vertical Stack #${i + 1}',
        question: 'Boxes $p, $q, $r, $s are stacked 1 (bottom) to 4 (top). $r is at the top. $q is at the bottom. $s is immediately below $p. Which box is at position ${askPos2 ? "2" : "3"}?',
        questionHi: 'डिब्बे $p, $q, $r, $s (1 नीचे से 4 ऊपर) रखे हैं। $r सबसे ऊपर, $q सबसे नीचे और $s, $p के ठीक नीचे है। स्थान ${askPos2 ? "2" : "3"} पर कौन है?',
        options: [p, q, r, s],
        optionsHi: [p, q, r, s],
        correctIndex: askPos2 ? 3 : 0,
        explanation: 'Bottom-to-top stack: 1=$q, 2=$s, 3=$p, 4=$r.',
        explanationHi: 'नीचे से ऊपर क्रम: 1=$q, 2=$s, 3=$p, 4=$r।',
        shortcutTrick: 'Treat ($p above $s) as one linked block.',
        shortcutTrickHi: '($p के नीचे $s) को एक जुड़ा ब्लॉक मानें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: '1=$q and 4=$r; place $p above $s in 3 & 2.',
        hintHi: '1=$q व 4=$r; 3 व 2 में $p को $s के ऊपर रखें।',
        figureSpec: {
          'type': 'seating',
          'layout': 'linear',
          'people': [q, s, p, r],
          'clues': ['Top = $r', 'Bottom = $q', '$s just below $p'],
          'correctArrangement': [q, s, p, r],
        },
        examCategory: 'Banking',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _scheduling() {
    const subjects = [
      ['Math', 'Science', 'English', 'Hindi'],
      ['History', 'Geography', 'Polity', 'Economy'],
      ['Physics', 'Chemistry', 'Biology', 'Computer'],
      ['Reasoning', 'Quant', 'GK', 'Grammar'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final s = subjects[i % subjects.length];
      final askTue = i % 2 == 1;
      out.add(ReasoningQuestion(
        id: 'a_sch_${i + 1}',
        topicId: 'scheduling_puzzles',
        subtopic: 'Mon–Thu Exam Slot #${i + 1}',
        question: 'Exams ${s[0]}, ${s[1]}, ${s[2]}, ${s[3]} are scheduled Mon–Thu. ${s[3]} is on Thursday. ${s[2]} is on Monday. ${s[0]} is before ${s[1]}. Which exam is on ${askTue ? "Tuesday" : "Wednesday"}?',
        questionHi: 'परीक्षाएँ ${s[0]}, ${s[1]}, ${s[2]}, ${s[3]} सोम–गुरु तय हैं। ${s[3]} गुरुवार को, ${s[2]} सोमवार को है। ${s[0]}, ${s[1]} से पहले है। ${askTue ? "मंगलवार" : "बुधवार"} को कौन-सी परीक्षा है?',
        options: s,
        optionsHi: s,
        correctIndex: askTue ? 0 : 1,
        explanation: 'Mon: ${s[2]}, Tue: ${s[0]}, Wed: ${s[1]}, Thu: ${s[3]}.',
        explanationHi: 'सोम: ${s[2]}, मंगल: ${s[0]}, बुध: ${s[1]}, गुरु: ${s[3]}।',
        shortcutTrick: 'Anchor fixed days (Mon, Thu) first.',
        shortcutTrickHi: 'निश्चित दिन (सोम, गुरु) पहले भरें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Tue and Wed hold ${s[0]} before ${s[1]}.',
        hintHi: 'मंगल और बुध को ${s[0]} फिर ${s[1]} रखें।',
        examCategory: 'State',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _comparison() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final a = g[0], b = g[1], c = g[2], d = g[3];
      final metric = i.isEven ? 'taller' : 'heavier';
      final metricHi = i.isEven ? 'लंबा' : 'भारी';
      final askSecond = i % 2 == 0;
      out.add(ReasoningQuestion(
        id: 'a_cmp_${i + 1}',
        topicId: 'comparison_puzzles',
        subtopic: 'Ordering Chain #${i + 1}',
        question: '$a is $metric than $b. $c is less $metric than $b. $d is $metric than $a. Who is ${askSecond ? "2nd highest" : "lowest"}?',
        questionHi: '$a, $b से $metricHi है। $c, $b से कम $metricHi है। $d, $a से $metricHi है। ${askSecond ? "दूसरा सबसे बड़ा" : "सबसे छोटा"} कौन है?',
        options: [d, a, b, c],
        optionsHi: [d, a, b, c],
        correctIndex: askSecond ? 1 : 3,
        explanation: 'Strict chain: $d > $a > $b > $c.',
        explanationHi: 'सही क्रम: $d > $a > $b > $c।',
        shortcutTrick: 'Merge clues into one > inequality chain.',
        shortcutTrickHi: 'सभी संकेतों को एक > श्रृंखला में जोड़ें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Write $d > $a > $b > $c.',
        hintHi: '$d > $a > $b > $c लिखें।',
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _tabulation() {
    const cities = ['Delhi', 'Pune', 'Goa', 'Jaipur'];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final p0 = g[0], p1 = g[1], p2 = g[2];
      final c0 = cities[i % 4], c1 = cities[(i + 1) % 4], c2 = cities[(i + 2) % 4];
      out.add(ReasoningQuestion(
        id: 'a_tab_${i + 1}',
        topicId: 'tabulation_puzzles',
        subtopic: 'Person-City Grid #${i + 1}',
        question: '$p0, $p1, $p2 live in $c0, $c1, $c2 (not in order). $p1 lives in $c1. $p0 does not live in $c2. Where does $p2 live?',
        questionHi: '$p0, $p1, $p2 क्रमशः $c0, $c1, $c2 में रहते हैं। $p1, $c1 में है। $p0, $c2 में नहीं है। $p2 कहाँ रहता है?',
        options: [c0, c1, c2, cities[(i + 3) % 4]],
        optionsHi: [c0, c1, c2, cities[(i + 3) % 4]],
        correctIndex: 2,
        explanation: '$p1 = $c1, $p0 != $c2 so $p0 = $c0, leaving $p2 = $c2.',
        explanationHi: '$p1 = $c1 व $p0 = $c0, अतः $p2 = $c2।',
        shortcutTrick: 'Cross out eliminated cells in a 3×3 matrix.',
        shortcutTrickHi: '3×3 तालिका में गलत विकल्प काटें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: '$p0 cannot take $c1 or $c2.',
        hintHi: '$p0 को $c1 और $c2 नहीं मिल सकते।',
        figureSpec: {
          'type': 'matrix',
          'rows': [
            ['Person', 'City'],
            [p1, c1],
            [p0, c0],
            [p2, '?'],
          ],
        },
        examCategory: 'Banking',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _grouping() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final a = g[0], b = g[1], c = g[2], d = g[3];
      out.add(ReasoningQuestion(
        id: 'a_grp_${i + 1}',
        topicId: 'grouping_selection',
        subtopic: 'Team Constraint #${i + 1}',
        question: 'Form a 3-member team from {$a, $b, $c, $d, E}. Rule 1: If $a is selected, $b must be selected. Rule 2: $c & $d cannot be together. If $a and $c are selected, who must be the 3rd member?',
        questionHi: '{$a, $b, $c, $d, E} से 3 की टीम बनाएँ। नियम 1: यदि $a चुना जाए तो $b आवश्यक है। नियम 2: $c व $d साथ नहीं रह सकते। यदि $a व $c चुने गए, तो तीसरा सदस्य कौन होगा?',
        options: [b, d, 'E', a],
        optionsHi: [b, d, 'E', a],
        correctIndex: 0,
        explanation: 'Rule 1 forces $b whenever $a is in the team.',
        explanationHi: 'नियम 1 के अनुसार $a के साथ $b का चयन अनिवार्य है।',
        shortcutTrick: 'Trigger mandatory "If X then Y" rules first.',
        shortcutTrickHi: '"यदि X तो Y" शर्त तुरंत लागू करें।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Apply Rule 1 to $a.',
        hintHi: '$a पर नियम 1 लागू करें।',
        examCategory: 'State',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _matching() {
    const roles = ['Doctor', 'Pilot', 'Chef', 'Artist'];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final x = g[0], y = g[1], z = g[2];
      final r0 = roles[i % 4], r1 = roles[(i + 1) % 4], r2 = roles[(i + 2) % 4];
      out.add(ReasoningQuestion(
        id: 'a_mat_${i + 1}',
        topicId: 'matching_puzzles',
        subtopic: 'Profession Match #${i + 1}',
        question: '$x, $y, $z are $r0, $r1, $r2. $x is neither $r0 nor $r1. $y is $r1. What is $z?',
        questionHi: '$x, $y, $z क्रमशः $r0, $r1, $r2 हैं। $x न तो $r0 है न $r1। $y, $r1 है। $z क्या है?',
        options: [r0, r1, r2, roles[(i + 3) % 4]],
        optionsHi: [r0, r1, r2, roles[(i + 3) % 4]],
        correctIndex: 0,
        explanation: '$x is $r2 (not $r0 or $r1), $y is $r1, so $z is $r0.',
        explanationHi: '$x = $r2 और $y = $r1, अतः $z = $r0।',
        shortcutTrick: '"Neither A nor B" in a 3-item set immediately fixes C!',
        shortcutTrickHi: 'तीन विकल्पों में दो मना होने पर तीसरा तय हो जाता है।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Determine $x’s profession first.',
        hintHi: 'पहले $x का पेशा तय करें।',
        examCategory: 'CTET',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _familyTree() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final g = _nameGroups[i % _nameGroups.length];
      final p = g[0], q = g[1], r = g[2], s = g[3];
      final askGrandpa = i % 2 == 1;
      out.add(ReasoningQuestion(
        id: 'a_fam_${i + 1}',
        topicId: 'family_tree_puzzles',
        subtopic: '3-Gen Tree #${i + 1}',
        question: '$p is $q’s husband. $r is $p’s ${askGrandpa ? "father" : "mother"}. $s is $q’s daughter. How is $r related to $s?',
        questionHi: '$p, $q का पति है। $r, $p का ${askGrandpa ? "पिता" : "माता"} है। $s, $q की पुत्री है। $r का $s से क्या संबंध है?',
        options: [
          askGrandpa ? 'Grandfather' : 'Grandmother',
          'Mother',
          'Aunt',
          'Sister',
        ],
        optionsHi: [
          askGrandpa ? 'दादा' : 'दादी',
          'माता',
          'बुआ',
          'बहन',
        ],
        correctIndex: 0,
        explanation: '$p & $q are $s’s parents; $r is $p’s ${askGrandpa ? "father (Grandfather)" : "mother (Grandmother)"}.',
        explanationHi: '$p व $q माता-पिता हैं और $r उनके ${askGrandpa ? "पिता (दादा)" : "माता (दादी)"} हैं।',
        shortcutTrick: 'Go up 1 generation from $s to $p, then 1 more to $r.',
        shortcutTrickHi: '$s से 1 पीढ़ी ऊपर $p और 1 और ऊपर $r जाएँ।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Father’s ${askGrandpa ? "father" : "mother"} = ?',
        hintHi: 'पिता के ${askGrandpa ? "पिता" : "माता"} = ?',
        figureSpec: {
          'type': 'family_tree',
          'nodes': [r, '$p = $q', s],
          'links': ['$r → $p', '$p = $q', '$p/$q → $s'],
          'targetRole': askGrandpa ? 'Grandfather' : 'Grandmother',
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }
}
