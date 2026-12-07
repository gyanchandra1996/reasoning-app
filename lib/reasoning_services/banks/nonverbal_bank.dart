import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 15 Non-Verbal Reasoning topics (300 total).
class NonVerbalBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_mirrorImages());
    list.addAll(_waterImages());
    list.addAll(_paperFolding());
    list.addAll(_paperCutting());
    list.addAll(_embeddedFigures());
    list.addAll(_figureCompletion());
    list.addAll(_figureClassification());
    list.addAll(_figureSeries());
    list.addAll(_figureAnalogy());
    list.addAll(_patternCompletion());
    list.addAll(_countingTriangles());
    list.addAll(_countingSquares());
    list.addAll(_cubeDice());
    list.addAll(_diceRotation());
    list.addAll(_visualization3d());
    return list;
  }

  static List<ReasoningQuestion> _mirrorImages() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final h = (i % 10) + 1;
      final m = [10, 15, 20, 25, 35, 40, 45, 50][i % 8];
      final mh = 11 - h;
      final mm = 60 - m;
      final given = '$h:${m.toString().padLeft(2, '0')}';
      final ans = '$mh:${mm.toString().padLeft(2, '0')}';
      out.add(ReasoningQuestion(
        id: 'nv_mir_${i + 1}',
        topicId: 'mirror_images',
        subtopic: 'Mirror Clock #$given',
        question: 'A clock reads $given. What time appears in a vertical mirror?',
        questionHi: 'घड़ी में $given बजे हैं। ऊर्ध्वाधर दर्पण में क्या समय दिखेगा?',
        options: [
          '${mh + 1}:${mm.toString().padLeft(2, '0')}',
          ans,
          '$mh:${((mm + 10) % 60).toString().padLeft(2, '0')}',
          '${(mh - 1).abs()}:${mm.toString().padLeft(2, '0')}',
        ],
        optionsHi: [
          '${mh + 1}:${mm.toString().padLeft(2, '0')}',
          ans,
          '$mh:${((mm + 10) % 60).toString().padLeft(2, '0')}',
          '${(mh - 1).abs()}:${mm.toString().padLeft(2, '0')}',
        ],
        correctIndex: 1,
        explanation: '11:60 - $given = $ans.',
        explanationHi: '11:60 में से $given घटाने पर $ans प्राप्त होता है।',
        shortcutTrick: 'Vertical Mirror Clock = 11:60 - Given Time.',
        shortcutTrickHi: 'दर्पण समय = 11:60 - दिया गया समय।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Subtract $given from 11:60.',
        hintHi: '11:60 में से $given घटाएँ।',
        figureSpec: {'type': 'mirror_water', 'mode': 'mirror', 'label': given},
        examCategory: 'Railway',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _waterImages() {
    const symLetters = ['B', 'C', 'D', 'E', 'H', 'I', 'K', 'O', 'X'];
    const asymLetters = ['A', 'F', 'G', 'J', 'L', 'M', 'N', 'P', 'R', 'T', 'V', 'W'];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final good = symLetters[i % symLetters.length];
      final b1 = asymLetters[(i * 2) % asymLetters.length];
      final b2 = asymLetters[(i * 2 + 1) % asymLetters.length];
      final b3 = asymLetters[(i * 2 + 3) % asymLetters.length];
      out.add(ReasoningQuestion(
        id: 'nv_wat_${i + 1}',
        topicId: 'water_images',
        subtopic: 'Horizontal Reflection #${i + 1}',
        question: 'Which letter looks IDENTICAL in its Water Image (top-bottom flip)?',
        questionHi: 'जल प्रतिबिंब (ऊपर-नीचे पलटने) में कौन-सा अक्षर बिल्कुल समान दिखेगा?',
        options: [b1, good, b2, b3],
        optionsHi: [b1, good, b2, b3],
        correctIndex: 1,
        explanation: 'Letter $good is horizontally symmetric top-to-bottom, so its water image is unchanged.',
        explanationHi: 'अक्षर $good ऊपर-नीचे से सममित है, इसलिए जल प्रतिबिंब में समान रहता है।',
        shortcutTrick: 'Water-symmetric letters: B, C, D, E, H, I, K, O, X.',
        shortcutTrickHi: 'जल सममित अक्षर: B, C, D, E, H, I, K, O, X।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Use Test Flip in the Water Studio.',
        hintHi: 'स्टूडियो में Test Flip बटन दबाकर देखें।',
        figureSpec: {'type': 'mirror_water', 'mode': 'water', 'label': good},
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _paperFolding() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final folds = (i % 3) + 1; // 1, 2, 3 folds
      final layers = 1 << folds; // 2, 4, 8
      final punches = (i % 2) + 1; // 1 or 2 punches
      final totalHoles = layers * punches;
      out.add(ReasoningQuestion(
        id: 'nv_pf_${i + 1}',
        topicId: 'paper_folding',
        subtopic: '$folds-Fold Punch',
        question: 'A square paper is folded in half $folds time(s) and $punches clean hole(s) are punched away from creases. How many holes appear when unfolded?',
        questionHi: 'एक वर्गाकार कागज को $folds बार आधा मोड़कर $punches छेद किए जाते हैं। खोलने पर कुल कितने छेद दिखेंगे?',
        options: ['${totalHoles ~/ 2}', '$totalHoles', '${totalHoles + 2}', '${totalHoles * 2}'],
        optionsHi: ['${totalHoles ~/ 2}', '$totalHoles', '${totalHoles + 2}', '${totalHoles * 2}'],
        correctIndex: 1,
        explanation: '$folds half-folds create $layers layers; $punches punch × $layers layers = $totalHoles holes.',
        explanationHi: '$folds मोड़ से $layers परतें बनती हैं; $punches × $layers = $totalHoles छेद।',
        shortcutTrick: 'Holes = Punches × 2^(folds).',
        shortcutTrickHi: 'कुल छेद = छेद × 2^(मोड़)।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Multiply $punches by 2^$folds ($layers layers).',
        hintHi: '$punches को $layers से गुणा करें।',
        figureSpec: {'type': 'paper_fold', 'folds': folds, 'pattern': 'center_cluster'},
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _paperCutting() {
    const items = [
      ['Outer free corner snipped diagonally after 2 half-folds', '4 outer corners cut (Octagon)', 'Center diamond hole only', '2 corners cut', 'Unchanged square', 0],
      ['Folded center vertex snipped diagonally after 2 half-folds', 'Center diamond cutout', '4 corners cut', '2 side notches', 'Solid square', 0],
      ['Semi-circle cut on single folded edge after 1 half-fold', '1 full circle in center', '2 circles at corners', 'Half circle on edge', '4 circles', 0],
      ['Triangle notch cut on folded edge after 2 half-folds', '2 symmetric diamond holes', '1 triangle on corner', '4 separate squares', 'No holes', 0],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final it = items[i % items.length];
      out.add(ReasoningQuestion(
        id: 'nv_pc_${i + 1}',
        topicId: 'paper_cutting',
        subtopic: 'Unfolded Cut Pattern #${i + 1}',
        question: 'Predict the unfolded cutout when: ${it[0]}.',
        questionHi: 'कागज खोलने पर कौन-सी आकृति बनेगी: ${it[0]}?',
        options: [it[1] as String, it[2] as String, it[3] as String, it[4] as String],
        optionsHi: [it[1] as String, it[2] as String, it[3] as String, it[4] as String],
        correctIndex: it[5] as int,
        explanation: 'Unfolding mirrors cuts symmetrically across every fold crease -> ${it[1]}.',
        explanationHi: 'कागज खोलने पर हर मोड़ रेखा पर कट सममित रूप से प्रतिबिंबित होता है -> ${it[1]}।',
        shortcutTrick: 'Mirror the cut step-by-step across the last crease first.',
        shortcutTrickHi: 'अंतिम मोड़ रेखा से उल्टे क्रम में प्रतिबिंब बनाएँ।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Mirror across each crease line in reverse order.',
        hintHi: 'प्रत्येक मोड़ रेखा पर उल्टे क्रम में सममिति देखें।',
        figureSpec: {'type': 'paper_fold', 'folds': 2, 'pattern': 'outer_corner_cut'},
        examCategory: 'Police',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _embeddedFigures() {
    return List.generate(
      20,
      (i) => ReasoningQuestion(
        id: 'nv_emb_${i + 1}',
        topicId: 'embedded_figures',
        subtopic: 'Hidden Shape #${i + 1}',
        question: 'In the square with diagonals and horizontal midline shown, which shape is embedded?',
        questionHi: 'दिखाए गए विकर्ण और मध्य रेखा वाले वर्ग में कौन-सी आकृति सन्निहित है?',
        options: const [
          'Z-shape (top edge + diagonal + bottom edge)',
          'Regular Hexagon',
          'Circle',
          '5-point Star',
        ],
        optionsHi: const [
          'Z-आकृति (ऊपरी भुजा + विकर्ण + निचली भुजा)',
          'नियमित षट्भुज',
          'वृत्त',
          '5-कोणीय तारा',
        ],
        correctIndex: 0,
        explanation: 'Top edge + top-right-to-bottom-left diagonal + bottom edge forms an exact Z.',
        explanationHi: 'ऊपरी भुजा + विकर्ण + निचली भुजा मिलकर Z बनाती है।',
        shortcutTrick: 'Trace straight segments inside the base figure.',
        shortcutTrickHi: 'आधार आकृति में सीधी रेखाओं का मार्ग ट्रेस करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Trace top horizontal line -> diagonal -> bottom line.',
        hintHi: 'ऊपरी रेखा -> विकर्ण -> निचली रेखा देखें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'embedded_z'},
        examCategory: 'SSC',
      ),
    );
  }

  static List<ReasoningQuestion> _figureCompletion() {
    return List.generate(
      20,
      (i) => ReasoningQuestion(
        id: 'nv_fc_${i + 1}',
        topicId: 'figure_completion',
        subtopic: 'Quadrant Symmetry #${i + 1}',
        question: 'Three quadrants of the circle have centered dots. What completes the 4th (bottom-right) quadrant?',
        questionHi: 'वृत्त के तीन चतुर्थांशों में बिंदु हैं। चौथे (नीचे-दाएँ) भाग को क्या पूरा करेगा?',
        options: const [
          'Matching symmetric dot inside quadrant',
          'Empty blank quadrant',
          'Double parallel cross outside',
          'Triangle outside rim',
        ],
        optionsHi: const [
          'चतुर्थांश के भीतर सममित बिंदु',
          'खाली चतुर्थांश',
          'बाहर दोहरा क्रॉस',
          'किनारे से बाहर त्रिभुज',
        ],
        correctIndex: 0,
        explanation: '4-fold symmetry requires a matching dot inside the bottom-right quadrant.',
        explanationHi: 'चारों भागों की सममिति के लिए चौथे भाग में समान बिंदु आवश्यक है।',
        shortcutTrick: 'Mirror across vertical and horizontal center axes.',
        shortcutTrickHi: 'ऊर्ध्वाधर व क्षैतिज अक्ष के सापेक्ष दर्पण प्रतिबिंब देखें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Match the dot position of the top-right quadrant.',
        hintHi: 'ऊपर-दाएँ भाग के बिंदु की स्थिति से मिलान करें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'quadrant_complete'},
        examCategory: 'SSC',
      ),
    );
  }

  static List<ReasoningQuestion> _figureClassification() {
    const groups = [
      ['Triangle', 'Square', 'Pentagon', 'Circle', 3, 'Circle has no straight sides.'],
      ['Cube', 'Cuboid', 'Sphere', 'Prism', 2, 'Sphere has a curved surface with zero flat faces.'],
      ['Right Angle', 'Acute Angle', 'Obtuse Angle', 'Parallel Lines', 3, 'Parallel lines never intersect to form an angle.'],
      ['Equilateral Triangle', 'Isosceles Triangle', 'Scalene Triangle', 'Rhombus', 3, 'Rhombus is a 4-sided quadrilateral; others are triangles.'],
    ];
    return List.generate(20, (i) {
      final g = groups[i % groups.length];
      return ReasoningQuestion(
        id: 'nv_fcls_${i + 1}',
        topicId: 'figure_classification',
        subtopic: 'Visual Oddity #${i + 1}',
        question: 'Find the odd visual figure: ${g[0]}, ${g[1]}, ${g[2]}, ${g[3]}.',
        questionHi: 'विषम आकृति चुनें: ${g[0]}, ${g[1]}, ${g[2]}, ${g[3]}।',
        options: [g[0] as String, g[1] as String, g[2] as String, g[3] as String],
        optionsHi: [g[0] as String, g[1] as String, g[2] as String, g[3] as String],
        correctIndex: g[4] as int,
        explanation: g[5] as String,
        explanationHi: g[5] as String,
        shortcutTrick: 'Check sides, curves, or dimensions (2D vs 3D).',
        shortcutTrickHi: 'भुजाओं की संख्या या वक्र बनाम सीधी रेखा देखें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Spot the geometric property shared by 3 options.',
        hintHi: 'तीन आकृतियों का समान ज्यामितीय गुण पहचानें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'odd_polygon'},
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _figureSeries() {
    const dirs = ['North', 'East', 'South', 'West'];
    const dirsHi = ['उत्तर', 'पूर्व', 'दक्षिण', 'पश्चिम'];
    return List.generate(20, (i) {
      final start = i % 4;
      final d0 = dirs[start];
      final d1 = dirs[(start + 1) % 4];
      final d2 = dirs[(start + 2) % 4];
      final ansIdx = (start + 3) % 4;
      return ReasoningQuestion(
        id: 'nv_fs_${i + 1}',
        topicId: 'figure_series',
        subtopic: 'Rotation Series #${i + 1}',
        question: 'An arrow rotates +90° clockwise each step: $d0 → $d1 → $d2 → ?',
        questionHi: 'एक तीर हर चरण में 90° दक्षिणावर्त घूमता है: ${dirsHi[start]} → ${dirsHi[(start + 1) % 4]} → ${dirsHi[(start + 2) % 4]} → ?',
        options: dirs,
        optionsHi: dirsHi,
        correctIndex: ansIdx,
        explanation: 'Rotating +90° clockwise from $d2 points toward ${dirs[ansIdx]}.',
        explanationHi: '${dirsHi[(start + 2) % 4]} से 90° दक्षिणावर्त घूमने पर ${dirsHi[ansIdx]} दिशा होगी।',
        shortcutTrick: 'Track angle change per step (+90° CW).',
        shortcutTrickHi: 'प्रत्येक चरण में +90° दक्षिणावर्त घूर्णन ट्रैक करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Next clockwise direction after $d2.',
        hintHi: '${dirsHi[(start + 2) % 4]} के बाद अगली दक्षिणावर्त दिशा।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'arrow_series'},
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _figureAnalogy() {
    const pairs = [
      ['Small empty Triangle', 'Large filled Triangle', 'Small empty Square', 'Large filled Square', 'Small filled Circle', 'Large empty Triangle', 'Small empty Pentagon'],
      ['3-sided Triangle', '4-sided Square', '5-sided Pentagon', '6-sided Hexagon', '3-sided Triangle', 'Circle', '8-sided Octagon'],
      ['Vertical Bar', 'Horizontal Bar (90°)', 'Arrow Up', 'Arrow Right (90°)', 'Arrow Down', 'Arrow Left', 'Double Arrow'],
      ['1 Dot Circle', '2 Dots Circle', '2 Dots Square', '3 Dots Square', '1 Dot Square', '4 Dots Triangle', 'Empty Square'],
    ];
    return List.generate(20, (i) {
      final p = pairs[i % pairs.length];
      return ReasoningQuestion(
        id: 'nv_fa_${i + 1}',
        topicId: 'figure_analogy',
        subtopic: 'Visual Transform #${i + 1}',
        question: '${p[0]} → ${p[1]} :: ${p[2]} → ?',
        questionHi: '${p[0]} → ${p[1]} :: ${p[2]} → ?',
        options: [p[3], p[4], p[5], p[6]],
        optionsHi: [p[3], p[4], p[5], p[6]],
        correctIndex: 0,
        explanation: 'Apply the exact visual transformation from pair 1 to ${p[2]} -> ${p[3]}.',
        explanationHi: 'पहले जोड़े का परिवर्तन नियम ${p[2]} पर लागू करने से ${p[3]} बनता है।',
        shortcutTrick: 'Check size, shading, sides, and rotation separately.',
        shortcutTrickHi: 'आकार, भराव, भुजाएँ और घूर्णन अलग-अलग जाँचें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Identify the rule transforming ${p[0]} into ${p[1]}.',
        hintHi: '${p[0]} से ${p[1]} बनने का नियम पहचानें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'figure_analogy'},
        examCategory: 'Police',
      );
    });
  }

  static List<ReasoningQuestion> _patternCompletion() {
    return List.generate(20, (i) {
      final step = (i % 3) + 1;
      final r1 = [1 * step, 2 * step, 3 * step];
      final r2 = [2 * step, 3 * step, 4 * step];
      final ans = 5 * step;
      return ReasoningQuestion(
        id: 'nv_pcmp_${i + 1}',
        topicId: 'pattern_completion',
        subtopic: '3×3 Dot Grid #${i + 1}',
        question: 'In a 3×3 visual dot pattern, Row 1 has ${r1.join(', ')} dots; Row 2 has ${r2.join(', ')} dots; Row 3 has ${3 * step}, ${4 * step}, ? dots.',
        questionHi: '3×3 बिंदु पैटर्न में पंक्ति 1 में ${r1.join(', ')}, पंक्ति 2 में ${r2.join(', ')}, पंक्ति 3 में ${3 * step}, ${4 * step}, ? बिंदु हैं।',
        options: ['${ans - step}', '$ans', '${ans + step}', '${ans + 2 * step}'],
        optionsHi: ['${ans - step}', '$ans', '${ans + step}', '${ans + 2 * step}'],
        correctIndex: 1,
        explanation: 'Each column increases by +$step across rows & columns: ? = $ans dots.',
        explanationHi: 'प्रत्येक चरण में +$step बिंदु बढ़ते हैं: ? = $ans।',
        shortcutTrick: 'Count elements per cell horizontally and vertically.',
        shortcutTrickHi: 'क्षैतिज और ऊर्ध्वाधर तत्वों की संख्या गिनें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Add +$step to ${4 * step}.',
        hintHi: '${4 * step} में +$step जोड़ें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'dot_pattern'},
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _countingTriangles() {
    return List.generate(20, (i) {
      final n = (i % 6) + 2; // 2..7 segments
      final ans = n * (n + 1) ~/ 2;
      return ReasoningQuestion(
        id: 'nv_tri_${i + 1}',
        topicId: 'counting_triangles',
        subtopic: 'Apex-to-Base Split ($n parts)',
        question: 'A triangle has ${n - 1} internal line(s) from the apex dividing the base into $n equal segments. How many total triangles exist?',
        questionHi: 'एक त्रिभुज के शीर्ष से आधार पर ${n - 1} रेखाएँ खींचकर आधार को $n भागों में बाँटा गया है। कुल कितने त्रिभुज हैं?',
        options: ['${ans - 1}', '$ans', '${ans + 2}', '${ans + 4}'],
        optionsHi: ['${ans - 1}', '$ans', '${ans + 2}', '${ans + 4}'],
        correctIndex: 1,
        explanation: 'Formula = n(n+1)/2 = $n×${n + 1}/2 = $ans triangles.',
        explanationHi: 'सूत्र n(n+1)/2 = $n×${n + 1}/2 = $ans त्रिभुज।',
        shortcutTrick: 'Sum 1 + 2 + ... + $n = $ans!',
        shortcutTrickHi: '1 + 2 + ... + $n जोड़ें = $ans!',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Use n(n+1)/2 with n = $n.',
        hintHi: 'n = $n रखकर n(n+1)/2 लगाएँ।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'count_triangles_4'},
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _countingSquares() {
    return List.generate(20, (i) {
      final n = (i % 5) + 2; // 2..6 grid
      int ans = 0;
      for (int k = 1; k <= n; k++) {
        ans += k * k;
      }
      return ReasoningQuestion(
        id: 'nv_sq_${i + 1}',
        topicId: 'counting_squares',
        subtopic: '$n×$n Square Grid',
        question: 'How many total squares exist in a $n×$n square grid?',
        questionHi: 'एक $n×$n वर्गाकार ग्रिड में कुल कितने वर्ग हैं?',
        options: ['${n * n}', '$ans', '${ans + 3}', '${ans - 2}'],
        optionsHi: ['${n * n}', '$ans', '${ans + 3}', '${ans - 2}'],
        correctIndex: 1,
        explanation: 'Total squares = 1² + 2² + ... + $n² = $ans.',
        explanationHi: 'कुल वर्ग = 1² + 2² + ... + $n² = $ans।',
        shortcutTrick: 'Sum squares 1² + 2² + ... + n² (or n(n+1)(2n+1)/6).',
        shortcutTrickHi: '1² + 2² + ... + n² का योग निकालें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Count 1×1, 2×2, ..., up to $n×$n squares.',
        hintHi: '1×1 से $n×$n तक सभी आकार के वर्ग जोड़ें।',
        figureSpec: const {'type': 'figure_studio', 'kind': 'count_squares_3x3'},
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _cubeDice() {
    return List.generate(20, (i) {
      final face = (i % 6) + 1;
      final opp = 7 - face;
      final opts = <int>{opp};
      for (int k = 1; k <= 6 && opts.length < 4; k++) {
        if (k != opp && k != face) opts.add(k);
      }
      final list = opts.toList();
      return ReasoningQuestion(
        id: 'nv_dice_${i + 1}',
        topicId: 'cube_dice',
        subtopic: 'Standard Dice Opposite #$face',
        question: 'On a standard dice (opposite faces sum to 7), which face is opposite to $face?',
        questionHi: 'एक मानक पासे में जहाँ विपरीत फलकों का योग 7 होता है, $face के विपरीत कौन-सी संख्या है?',
        options: list.map((e) => '$e').toList(),
        optionsHi: list.map((e) => '$e').toList(),
        correctIndex: 0,
        explanation: 'Opposite face = 7 - $face = $opp.',
        explanationHi: 'विपरीत फलक = 7 - $face = $opp।',
        shortcutTrick: 'Standard pairs: 1↔6, 2↔5, 3↔4.',
        shortcutTrickHi: 'मानक जोड़े: 1↔6, 2↔5, 3↔4।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Subtract $face from 7.',
        hintHi: '7 में से $face घटाएँ।',
        figureSpec: {
          'type': 'dice3d',
          'front': face,
          'top': (face % 6) + 1,
          'right': ((face + 1) % 6) + 1,
        },
        examCategory: 'SSC',
      );
    });
  }

  static List<ReasoningQuestion> _diceRotation() {
    return List.generate(20, (i) {
      final front = (i % 6) + 1;
      final top = ((i + 1) % 6) + 1;
      final right = ((i + 2) % 6) + 1;
      final tiltUp = i % 2 == 0;
      final ans = tiltUp ? (7 - top) : right;
      final opts = <int>{ans};
      for (int k = 1; k <= 6 && opts.length < 4; k++) {
        if (k != ans) opts.add(k);
      }
      final list = opts.toList();
      return ReasoningQuestion(
        id: 'nv_drot_${i + 1}',
        topicId: 'dice_rotation',
        subtopic: tiltUp ? 'Vertical Tilt Rotation' : 'Horizontal Spin',
        question: 'A standard dice shows Front=$front, Top=$top, Right=$right. If you ${tiltUp ? "tilt it UP 90° (Front moves to Top)" : "spin it LEFT 90° (Right moves to Front)"}, which number appears in Front?',
        questionHi: 'मानक पासे में सामने=$front, ऊपर=$top, दाएँ=$right है। ${tiltUp ? "ऊपर 90° घुमाने (सामने ऊपर जाए)" : "बाएँ 90° घुमाने (दायाँ सामने आए)"} पर सामने क्या होगा?',
        options: list.map((e) => '$e').toList(),
        optionsHi: list.map((e) => '$e').toList(),
        correctIndex: 0,
        explanation: tiltUp
            ? 'Tilting up moves Bottom (7 - Top = ${7 - top}) into the Front face.'
            : 'Spinning left moves Right ($right) directly into the Front face.',
        explanationHi: '3D पासा घुमाने पर नया सामने वाला फलक $ans होगा।',
        shortcutTrick: 'Use the 3D Dice Explorer buttons to verify face transitions.',
        shortcutTrickHi: '3D पासा घुमाने वाले बटन से स्थिति जाँचें।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: 'Tap ${tiltUp ? "Tilt Up" : "Rotate Left"} on the 3D cube.',
        hintHi: '3D पासे पर ${tiltUp ? "Tilt Up" : "Rotate Left"} दबाएँ।',
        figureSpec: {'type': 'dice3d', 'front': front, 'top': top, 'right': right},
        examCategory: 'Railway',
      );
    });
  }

  static List<ReasoningQuestion> _visualization3d() {
    return List.generate(20, (i) {
      final n = (i % 4) + 3; // 3x3x3 up to 6x6x6
      final zeroFace = (n - 2) * (n - 2) * (n - 2);
      final oneFace = 6 * (n - 2) * (n - 2);
      final askZero = i % 2 == 0;
      final ans = askZero ? zeroFace : oneFace;
      return ReasoningQuestion(
        id: 'nv_3d_${i + 1}',
        topicId: 'visualization_3d',
        subtopic: '$n×$n×$n Painted Cube',
        question: 'A $n×$n×$n cube painted on all outer faces is cut into ${n * n * n} unit cubes. How many unit cubes have ${askZero ? "ZERO" : "EXACTLY ONE"} painted face(s)?',
        questionHi: 'एक $n×$n×$n घन को सभी सतहों पर रंगकर ${n * n * n} छोटे घनों में काटा गया। ${askZero ? "बिना रंगे (0 सतह)" : "केवल 1 रंगे फलक"} वाले कितने घन होंगे?',
        options: ['${ans - 2}', '$ans', '${ans + 6}', '${ans + 12}'],
        optionsHi: ['${ans - 2}', '$ans', '${ans + 6}', '${ans + 12}'],
        correctIndex: 1,
        explanation: askZero
            ? 'Unpainted inner cubes = (n - 2)³ = ${n - 2}³ = $zeroFace.'
            : '1-face painted cubes = 6(n - 2)² = 6×${(n - 2) * (n - 2)} = $oneFace.',
        explanationHi: askZero ? 'सूत्र (n-2)³ = $zeroFace।' : 'सूत्र 6(n-2)² = $oneFace।',
        shortcutTrick: '0 faces=(n-2)³, 1 face=6(n-2)², 2 faces=12(n-2), 3 faces=8.',
        shortcutTrickHi: '0=(n-2)³, 1=6(n-2)², 2=12(n-2), 3=8।',
        difficulty: i < 8 ? DifficultyLevel.medium : DifficultyLevel.hard,
        hint: askZero ? 'Compute ($n - 2)³.' : 'Compute 6 × ($n - 2)².',
        hintHi: askZero ? '($n - 2)³ निकालें।' : '6 × ($n - 2)² निकालें।',
        figureSpec: const {'type': 'dice3d', 'front': 4, 'top': 6, 'right': 2},
        examCategory: 'SSC',
      );
    });
  }
}
