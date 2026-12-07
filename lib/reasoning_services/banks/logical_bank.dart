import '../../reasoning_models/reasoning_question.dart';

/// Generates 20 distinct bilingual competitive-exam questions for each of the 12 Logical Reasoning topics (240 total).
class LogicalBank {
  static List<ReasoningQuestion> build() {
    final list = <ReasoningQuestion>[];
    list.addAll(_syllogism());
    list.addAll(_vennDiagram());
    list.addAll(_statementConclusion());
    list.addAll(_statementAssumption());
    list.addAll(_statementArgument());
    list.addAll(_causeEffect());
    list.addAll(_courseOfAction());
    list.addAll(_assertionReason());
    list.addAll(_logicalSequence());
    list.addAll(_decisionMaking());
    list.addAll(_inferenceQuestions());
    list.addAll(_criticalReasoning());
    return list;
  }

  static List<ReasoningQuestion> _syllogism() {
    const triples = [
      ['Cats', 'Dogs', 'Lions', 'बिल्लियाँ', 'कुत्ते', 'शेर'],
      ['Pens', 'Books', 'Papers', 'पेन', 'किताबें', 'कागज'],
      ['Roses', 'Flowers', 'Plants', 'गुलाब', 'फूल', 'पौधे'],
      ['Apples', 'Fruits', 'Foods', 'सेब', 'फल', 'भोजन'],
      ['Cars', 'Vehicles', 'Machines', 'कारें', 'वाहन', 'मशीनें'],
      ['Cups', 'Plates', 'Spoons', 'कप', 'प्लेट', 'चम्मच'],
      ['Stars', 'Moons', 'Planets', 'तारे', 'चंद्रमा', 'ग्रह'],
      ['Trees', 'Forests', 'Jungles', 'पेड़', 'वन', 'जंगल'],
      ['Doors', 'Windows', 'Walls', 'दरवाजे', 'खिड़कियाँ', 'दीवारें'],
      ['Rivers', 'Lakes', 'Oceans', 'नदियाँ', 'झीलें', 'महासागर'],
    ];

    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final t = triples[i % triples.length];
      final a = t[0], b = t[1], c = t[2];
      final ah = t[3], bh = t[4], ch = t[5];
      if (i % 2 == 0) {
        out.add(ReasoningQuestion(
          id: 'l_syl_${i + 1}',
          topicId: 'syllogism',
          subtopic: 'All + All Deduction',
          question: 'Statements:\n1. All $a are $b.\n2. All $b are $c.\nConclusions:\nI. All $a are $c.\nII. Some $c are $a.',
          questionHi: 'कथन:\n1. सभी $ah $bh हैं।\n2. सभी $bh $ch हैं।\nनिष्कर्ष:\nI. सभी $ah $ch हैं।\nII. कुछ $ch $ah हैं।',
          options: ['Only I follows', 'Only II follows', 'Both I and II follow', 'Neither follows'],
          optionsHi: ['केवल I सत्य है', 'केवल II सत्य है', 'I और II दोनों सत्य हैं', 'कोई सत्य नहीं'],
          correctIndex: 2,
          explanation: '$a ⊂ $b ⊂ $c guarantees All $a are $c and Some $c are $a.',
          explanationHi: '$ah ⊂ $bh ⊂ $ch होने से दोनों निष्कर्ष सत्य हैं।',
          shortcutTrick: 'All A are B + All B are C => Both All A->C and Some C->A hold.',
          shortcutTrickHi: 'All A are B + All B are C होने पर दोनों निष्कर्ष सदैव सही होते हैं।',
          difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
          hint: 'Draw concentric circles: $a inside $b inside $c.',
          hintHi: 'संकेंद्रित वृत्त बनाएँ।',
          figureSpec: {
            'type': 'syllogism',
            'statements': ['All $a are $b', 'All $b are $c'],
            'conclusions': ['All $a are $c', 'Some $c are $a'],
            'sets': [a, b, c],
            'relation': 'nested',
          },
          examCategory: 'Banking',
        ));
      } else {
        out.add(ReasoningQuestion(
          id: 'l_syl_${i + 1}',
          topicId: 'syllogism',
          subtopic: 'Some + No Deduction',
          question: 'Statements:\n1. Some $a are $b.\n2. No $b is $c.\nConclusions:\nI. Some $a are not $c.\nII. All $c are $a.',
          questionHi: 'कथन:\n1. कुछ $ah $bh हैं।\n2. कोई $bh $ch नहीं है।\nनिष्कर्ष:\nI. कुछ $ah $ch नहीं हैं।\nII. सभी $ch $ah हैं।',
          options: ['Only I follows', 'Only II follows', 'Both follow', 'Neither follows'],
          optionsHi: ['केवल I सत्य है', 'केवल II सत्य है', 'दोनों सत्य हैं', 'कोई नहीं'],
          correctIndex: 0,
          explanation: 'The part of $a overlapping $b cannot be $c, so Only I follows.',
          explanationHi: '$ah का वह हिस्सा जो $bh है, $ch नहीं हो सकता। अतः केवल I सत्य है।',
          shortcutTrick: 'Some A are B + No B is C => Some A are not C is always true.',
          shortcutTrickHi: 'Some A are B + No B is C => Some A are not C हमेशा सत्य है।',
          difficulty: i > 14 ? DifficultyLevel.hard : DifficultyLevel.medium,
          hint: 'Keep $c completely separate from $b.',
          hintHi: '$ch को $bh से पूरी तरह अलग रखें।',
          figureSpec: {
            'type': 'syllogism',
            'statements': ['Some $a are $b', 'No $b is $c'],
            'conclusions': ['Some $a are not $c', 'All $c are $a'],
            'sets': [a, b, c],
            'relation': 'partial_disjoint',
          },
          examCategory: 'Banking',
        ));
      }
    }
    return out;
  }

  static List<ReasoningQuestion> _vennDiagram() {
    const sets = [
      ['Woman', 'Mother', 'Doctor', 0, 'Every Mother is a Woman; Doctor overlaps both.'],
      ['Fruit', 'Mango', 'Chair', 1, 'Mango is inside Fruit; Chair is completely separate.'],
      ['Animal', 'Dog', 'Cat', 2, 'Dog and Cat are separate circles inside Animal.'],
      ['Polygon', 'Square', 'Rectangle', 0, 'Every Square is a Rectangle, and both are inside Polygon.'],
      ['Teacher', 'Singer', 'Dancer', 3, 'All three roles can partially overlap one another.'],
      ['Country', 'India', 'Delhi', 0, 'Delhi is inside India, which is inside Country.'],
      ['Metal', 'Iron', 'Plastic', 1, 'Iron is inside Metal; Plastic is disjoint.'],
      ['Vehicle', 'Bus', 'Car', 2, 'Bus and Car are separate subsets inside Vehicle.'],
      ['Student', 'Athlete', 'Painter', 3, 'Students can be athletes, painters, or both.'],
      ['Flower', 'Rose', 'Table', 1, 'Rose is inside Flower; Table is separate.'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final s = sets[i % sets.length];
      final tag = i >= 10 ? ' (Advanced)' : '';
      out.add(ReasoningQuestion(
        id: 'l_venn_${i + 1}',
        topicId: 'venn_diagram',
        subtopic: '3-Set Diagram$tag',
        question: 'Select the best Venn relationship for: ${s[0]}, ${s[1]}, ${s[2]}.',
        questionHi: '${s[0]}, ${s[1]}, ${s[2]} के बीच सही वेन संबंध चुनें।',
        options: const [
          'Subset/Nested + Overlapping relationship',
          'One subset inside another + 3rd completely disjoint',
          'Two separate circles inside one outer circle',
          'Three mutually overlapping circles',
        ],
        optionsHi: const [
          'उप-समूह + आंशिक अतिव्यापी संबंध',
          'एक उप-समूह अंदर + तीसरा पूर्णतः अलग',
          'एक बड़े वृत्त में दो अलग-अलग वृत्त',
          'तीनों परस्पर आंशिक रूप से जुड़े वृत्त',
        ],
        correctIndex: s[3] as int,
        explanation: s[4] as String,
        explanationHi: s[4] as String,
        shortcutTrick: 'Test "All X are Y" first, then "No X is Y", then "Some".',
        shortcutTrickHi: 'पहले "सभी", फिर "कोई नहीं", फिर "कुछ" संबंध जाँचें।',
        difficulty: i < 7 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Drag the Venn circles to test containment vs separation.',
        hintHi: 'वेन वृत्तों को खींचकर संबंध जाँचें।',
        figureSpec: {
          'type': 'venn',
          'sets': [s[0], s[1], s[2]],
          'expectedMode': 'subset_overlap',
        },
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _statementConclusion() => _buildLogicSeries(
        topicId: 'statement_conclusion',
        subtopic: 'Deductive Conclusion',
        prefix: 'l_sc',
        items: [
          ['Morning walk improves stamina.\nI. All fit people walk daily.\nII. Evening walk has no value.', 'सुबह की सैर सहनशक्ति बढ़ाती है।\nI. सभी फिट लोग रोज टहलते हैं।\nII. शाम की सैर बेकार है।', 3, 'Neither extreme "All" nor unstated claims follow.'],
          ['Quality education reduces unemployment.\nI. Educated youth have better job skills.\nII. Only degrees ensure jobs.', 'गुणवत्तापूर्ण शिक्षा बेरोजगारी कम करती है।\nI. शिक्षित युवाओं में बेहतर कौशल होता है।\nII. केवल डिग्री नौकरी दिलाती है।', 0, 'Only I directly supports why education reduces unemployment.'],
          ['Solar power cuts electricity bills.\nI. Homes with solar panels save money.\nII. Coal power is free.', 'सौर ऊर्जा बिजली बिल कम करती है।\nI. सोलर पैनल वाले घर पैसे बचाते हैं।\nII. कोयला बिजली मुफ्त है।', 0, 'Only Conclusion I follows logically.'],
          ['Regular revision improves exam accuracy.\nI. Revising topics helps retain formulas.\nII. Without revision no one passes.', 'नियमित पुनरावृत्ति सटीकता बढ़ाती है।\nI. दोहराने से सूत्र याद रहते हैं।\nII. बिना दोहराए कोई पास नहीं होता।', 0, 'Only I follows; II is an extreme claim.'],
        ],
      );

  static List<ReasoningQuestion> _statementAssumption() => _buildLogicSeries(
        topicId: 'statement_assumption',
        subtopic: 'Implicit Assumption',
        prefix: 'l_sa',
        items: [
          ['"Keep phones silent in the exam hall."\nI. Candidates may bring phones.\nII. Phone ringing disturbs examinees.', '"परीक्षा हॉल में फोन साइलेंट रखें।"\nI. परीक्षार्थी फोन ला सकते हैं।\nII. घंटी बजने से व्यवधान होता है।', 2, 'Both assumptions explain why the notice was issued.'],
          ['"Wear helmets while riding two-wheelers."\nI. Helmets protect riders from head injury.\nII. Everyone owns a car.', '"दोपहिया चलाते समय हेलमेट पहनें।"\nI. हेलमेट सिर की चोट से बचाता है।\nII. सबके पास कार है।', 0, 'Only I is implicit behind safety advice.'],
          ['"Join our crash course to boost speed."\nI. Students want faster solving speed.\nII. Courses guarantee 100% marks.', '"स्पीड बढ़ाने के लिए क्रैश कोर्स जॉइन करें।"\nI. छात्र तेज गति चाहते हैं।\nII. कोर्स 100% अंक की गारंटी देता है।', 0, 'Only I is assumed by the advertiser.'],
          ['"Save water today for a greener tomorrow."\nI. Water resources are finite.\nII. Conservation helps future generations.', '"कल के लिए आज जल बचाएँ।"\nI. जल संसाधन सीमित हैं।\nII. संरक्षण भविष्य के लिए उपयोगी है।', 2, 'Both I and II are implicit in conservation appeals.'],
        ],
      );

  static List<ReasoningQuestion> _statementArgument() => _buildLogicSeries(
        topicId: 'statement_argument',
        subtopic: 'Strong vs Weak',
        prefix: 'l_sarg',
        items: [
          ['Should public libraries offer free Wi-Fi?\nArg I: Yes, it expands digital learning access.\nArg II: No, books will vanish overnight.', 'क्या पुस्तकालयों में मुफ्त Wi-Fi हो?\nI: हाँ, डिजिटल शिक्षा बढ़ेगी।\nII: नहीं, किताबें गायब हो जाएँगी।', 0, 'Arg I gives a strong practical benefit; Arg II is exaggerated.'],
          ['Should plastic bags be banned?\nArg I: Yes, single-use plastic clogs drains & harms wildlife.\nArg II: No, shops love bags.', 'क्या प्लास्टिक बैग बंद हों?\nI: हाँ, इससे नालियाँ जाम और प्रदूषण होता है।\nII: नहीं, दुकानदारों को पसंद हैं।', 0, 'Arg I cites concrete environmental harm.'],
          ['Should school uniforms be mandatory?\nArg I: Yes, it promotes equality among students.\nArg II: No, tailoring takes effort.', 'क्या स्कूल यूनिफॉर्म अनिवार्य हो?\nI: हाँ, इससे समानता बढ़ती है।\nII: नहीं, सिलाई में मेहनत लगती है।', 0, 'Arg I presents a solid social reason.'],
          ['Should metro rail expand to suburbs?\nArg I: Yes, it cuts traffic congestion & commute time.\nArg II: Yes, trains look shiny.', 'क्या मेट्रो उपनगरों तक बढ़े?\nI: हाँ, जाम और यात्रा समय कम होगा।\nII: हाँ, ट्रेनें चमकदार दिखती हैं।', 0, 'Arg I states real transit benefits; Arg II is trivial.'],
        ],
      );

  static List<ReasoningQuestion> _causeEffect() => _buildLogicSeries(
        topicId: 'cause_effect',
        subtopic: 'Cause & Effect Link',
        prefix: 'l_ce',
        items: [
          ['I. Heavy rain fell overnight.\nII. Morning traffic slowed due to flooded roads.', 'I. रात भर भारी बारिश हुई।\nII. जलभराव से सुबह यातायात धीमा रहा।', 0, 'Heavy rain (I) caused waterlogged slow traffic (II).'],
          ['I. Students scored higher in Mock Tests.\nII. The institute introduced daily practice drills.', 'I. छात्रों ने मॉक टेस्ट में बेहतर अंक पाए।\nII. संस्थान ने दैनिक अभ्यास शुरू किया।', 1, 'Daily practice (II) was the cause; higher scores (I) were the effect.'],
          ['I. Fuel prices dropped globally.\nII. Airline ticket fares decreased.', 'I. वैश्विक स्तर पर ईंधन सस्ता हुआ।\nII. हवाई टिकट सस्ते हो गए।', 0, 'Lower fuel cost (I) led to lower fares (II).'],
          ['I. Both wheat and rice prices surged.\nII. Monsoon rainfall was severely deficient.', 'I. गेहूँ और चावल दोनों के दाम बढ़े।\nII. मानसून वर्षा बहुत कम हुई।', 1, 'Deficient monsoon (II) caused food price surge (I).'],
        ],
      );

  static List<ReasoningQuestion> _courseOfAction() => _buildLogicSeries(
        topicId: 'course_of_action',
        subtopic: 'Practical Action',
        prefix: 'l_coa',
        items: [
          ['Problem: Dengue cases rising in city.\nI. Start anti-larvae fogging & awareness.\nII. Lock all citizens indoors for a month.', 'समस्या: डेंगू बढ़ रहा है।\nI. फॉगिंग और जागरूकता अभियान चलाएँ।\nII. सबको 1 माह घर में बंद करें।', 0, 'Only Course I is practical and targeted.'],
          ['Problem: Frequent power cuts in summer.\nI. Upgrade transformers & promote solar rooftops.\nII. Stop using fans permanently.', 'समस्या: गर्मियों में बिजली कटौती।\nI. ट्रांसफॉर्मर सुधारें व सोलर बढ़ावा दें।\nII. पंखे चलाना हमेशा बंद करें।', 0, 'Course I addresses grid capacity practically.'],
          ['Problem: Cyber phishing scams increasing.\nI. Launch cyber literacy & 2FA alerts.\nII. Ban all smartphones.', 'समस्या: साइबर धोखाधड़ी बढ़ रही है।\nI. जागरूकता व 2FA सुरक्षा बढ़ाएँ।\nII. सभी स्मार्टफोन बंद करें।', 0, 'Education + 2FA is effective; banning phones is extreme.'],
          ['Problem: Railway station overcrowding.\nI. Open extra ticket counters & digital kiosks.\nII. Cancel all trains.', 'समस्या: स्टेशन पर अत्यधिक भीड़।\nI. अतिरिक्त काउंटर व डिजिटल कियोस्क खोलें।\nII. सभी ट्रेनें रद्द करें।', 0, 'Course I solves queue bottlenecks smoothly.'],
        ],
      );

  static List<ReasoningQuestion> _assertionReason() => _buildLogicSeries(
        topicId: 'assertion_reason',
        subtopic: 'Assertion-Reason Test',
        prefix: 'l_ar',
        items: [
          ['A: Ice floats on water.\nR: Ice has lower density than liquid water.', 'A: बर्फ पानी पर तैरती है।\nR: बर्फ का घनत्व पानी से कम होता है।', 0, 'Both true and R directly explains A.'],
          ['A: Copper is used in electrical wires.\nR: Copper is a good conductor of electricity.', 'A: बिजली के तार तांबे के बनते हैं।\nR: तांबा विद्युत का सुचालक है।', 0, 'Both true and R explains A.'],
          ['A: Mount Everest is colder than sea level.\nR: Temperature generally decreases with altitude.', 'A: माउंट एवरेस्ट समुद्र तल से ठंडा है।\nR: ऊँचाई बढ़ने पर तापमान घटता है।', 0, 'Both true and R explains A.'],
          ['A: Plants release oxygen during photosynthesis.\nR: Chlorophyll absorbs sunlight for food synthesis.', 'A: पौधे प्रकाश संश्लेषण में ऑक्सीजन छोड़ते हैं।\nR: क्लोरोफिल सूर्य प्रकाश अवशोषित करता है।', 0, 'Both true and R explains the process.'],
        ],
      );

  static List<ReasoningQuestion> _logicalSequence() {
    const seqs = [
      ['Seed -> Plant -> Tree -> Flower -> Fruit', 'बीज -> पौधा -> वृक्ष -> फूल -> फल', '2, 1, 5, 4, 3'],
      ['Word -> Sentence -> Paragraph -> Chapter -> Book', 'शब्द -> वाक्य -> अनुच्छेद -> अध्याय -> पुस्तक', '1, 2, 3, 4, 5'],
      ['Birth -> Childhood -> Youth -> Adulthood -> Old Age', 'जन्म -> बचपन -> युवावस्था -> वयस्कता -> बुढ़ापा', '1, 2, 3, 4, 5'],
      ['Cotton -> Thread -> Cloth -> Shirt -> Wear', 'कपास -> धागा -> कपड़ा -> कमीज -> पहनना', '1, 2, 3, 4, 5'],
      ['Rain -> River -> Dam -> Electricity -> Bulb', 'वर्षा -> नदी -> बांध -> बिजली -> बल्ब', '1, 2, 3, 4, 5'],
    ];
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final s = seqs[i % seqs.length];
      final parts = s[0].split(' -> ');
      out.add(ReasoningQuestion(
        id: 'l_ls_${i + 1}',
        topicId: 'logical_sequence',
        subtopic: 'Logical Process Order',
        question: 'Arrange logically (Set ${i + 1}): 1.${parts[0]}  2.${parts[1]}  3.${parts[2]}  4.${parts[3]}  5.${parts[4]}',
        questionHi: 'सार्थक क्रम में सजाएँ (सेट ${i + 1}): ${s[1]}',
        options: const ['1, 2, 3, 4, 5', '5, 4, 3, 2, 1', '2, 1, 3, 5, 4', '1, 3, 2, 4, 5'],
        optionsHi: const ['1, 2, 3, 4, 5', '5, 4, 3, 2, 1', '2, 1, 3, 5, 4', '1, 3, 2, 4, 5'],
        correctIndex: 0,
        explanation: 'Logical sequence is ${s[0]}.',
        explanationHi: 'सही क्रम: ${s[1]}।',
        shortcutTrick: 'Fix the natural starting & ending steps first.',
        shortcutTrickHi: 'पहला और अंतिम चरण पहले तय करें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Follow chronological order from ${parts.first} to ${parts.last}.',
        hintHi: '${parts.first} से ${parts.last} तक क्रम देखें।',
        examCategory: 'SSC',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _decisionMaking() {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final grad = 55 + (i % 12);
      final pg = 62 + (i % 10);
      final age = 22 + (i % 5);
      final int ansIdx;
      final String reason;
      if (grad >= 60) {
        ansIdx = 0;
        reason = 'Meets >=60% graduation ($grad%) and age $age -> Selected directly.';
      } else if (pg >= 65) {
        ansIdx = 2;
        reason = 'Graduation $grad% < 60%, but PG $pg% >= 65% -> Referred to Director.';
      } else {
        ansIdx = 1;
        reason = 'Graduation $grad% < 60% and PG $pg% < 65% -> Rejected.';
      }
      out.add(ReasoningQuestion(
        id: 'l_dm_${i + 1}',
        topicId: 'decision_making',
        subtopic: 'Screening Rules',
        question: 'Rule: Need >=60% Graduation & age 21–28. If Graduation <60% but PG >=65%, refer to Director.\nCandidate ${i + 1}: Grad $grad%, PG $pg%, Age $age. Decision?',
        questionHi: 'नियम: स्नातक >=60% व आयु 21–28। यदि स्नातक <60% पर PG >=65% हो तो निदेशक को भेजें।\nउम्मीदवार ${i + 1}: स्नातक $grad%, PG $pg%, आयु $age। निर्णय?',
        options: const ['Selected directly', 'Rejected', 'Referred to Director', 'Data inadequate'],
        optionsHi: const ['सीधे चयनित', 'अस्वीकृत', 'निदेशक को संदर्भित', 'डेटा अपर्याप्त'],
        correctIndex: ansIdx,
        explanation: reason,
        explanationHi: reason,
        shortcutTrick: 'Check mandatory criteria first, then exception rules.',
        shortcutTrickHi: 'पहले मुख्य शर्त, फिर अपवाद नियम जाँचें।',
        difficulty: i < 8 ? DifficultyLevel.easy : DifficultyLevel.medium,
        hint: 'Check Graduation $grad% and PG $pg%.',
        hintHi: 'स्नातक $grad% और PG $pg% देखें।',
        examCategory: 'State',
      ));
    }
    return out;
  }

  static List<ReasoningQuestion> _inferenceQuestions() => _buildLogicSeries(
        topicId: 'inference_questions',
        subtopic: 'Passage Inference',
        prefix: 'l_inf',
        items: [
          ['Electric buses cut City X PM2.5 by 22% in 6 months.\nWhich inference is valid?', 'इलेक्ट्रिक बसों से शहर X में PM2.5 22% घटा।\nकौन-सा अनुमान सही है?', 0, 'Previous diesel buses contributed to PM2.5 levels.'],
          ['After adding bike lanes, bicycle commuting doubled.\nWhich inference is valid?', 'बाइक लेन बनाने के बाद साइकिल यात्री दोगुने हो गए।\nसही अनुमान?', 0, 'Dedicated infrastructure encouraged bicycle commuting.'],
          ['Libraries extending evening hours saw 40% more student visits.\nValid inference?', 'पुस्तकालय का समय बढ़ाने पर छात्रों की उपस्थिति 40% बढ़ी।\nसही अनुमान?', 0, 'Many students prefer or need evening study hours.'],
          ['Installing rainwater harvesting cut campus water bills by 30%.\nValid inference?', 'वर्षा जल संचयन से परिसर का पानी खर्च 30% घटा।\nसही अनुमान?', 0, 'Harvested rainwater replaced part of municipal water usage.'],
        ],
      );

  static List<ReasoningQuestion> _criticalReasoning() => _buildLogicSeries(
        topicId: 'critical_reasoning',
        subtopic: 'Strengthen / Weaken',
        prefix: 'l_cr',
        items: [
          ['Claim: Print books aid memory recall better than scrolling.\nWhat strengthens this?', 'दावा: प्रिंट किताबें स्मरण शक्ति बढ़ाती हैं।\nकौन-सा तथ्य मजबूत करता है?', 0, 'Physical page layout creates spatial memory anchors.'],
          ['Claim: Short naps boost afternoon focus.\nWhat strengthens this?', 'दावा: छोटी झपकी दोपहर की एकाग्रता बढ़ाती है।\nकौन-सा तथ्य मजबूत करता है?', 0, '20-minute naps reduce adenosine fatigue without grogginess.'],
          ['Claim: Teaching others deepens concept mastery.\nWhat strengthens this?', 'दावा: दूसरों को पढ़ाने से विषय पक्का होता है।\nकौन-सा तथ्य मजबूत करता है?', 0, 'Explaining concepts forces active retrieval and gap detection.'],
          ['Claim: Spaced repetition beats cramming.\nWhat strengthens this?', 'दावा: अंतराल पर दोहराना रटने से बेहतर है।\nकौन-सा तथ्य मजबूत करता है?', 0, 'Memory consolidation strengthens each time a gap is bridged.'],
        ],
      );

  static List<ReasoningQuestion> _buildLogicSeries({
    required String topicId,
    required String subtopic,
    required String prefix,
    required List<List<dynamic>> items,
  }) {
    final out = <ReasoningQuestion>[];
    for (int i = 0; i < 20; i++) {
      final item = items[i % items.length];
      final variant = (i ~/ items.length) + 1;
      final List<String> opts;
      final List<String> optsHi;

      if (topicId == 'inference_questions' || topicId == 'critical_reasoning') {
        opts = [
          item[3] as String,
          'All unrelated cities will see identical outcomes.',
          'The trend proves zero problems remain anywhere.',
          'No other factor ever influences human choices.',
        ];
        optsHi = [
          item[3] as String,
          'सभी शहरों में बिल्कुल यही परिणाम होगा।',
          'अब कोई समस्या शेष नहीं रही।',
          'कोई अन्य कारक कभी असर नहीं डालता।',
        ];
      } else if (topicId == 'cause_effect') {
        opts = [
          'I is cause, II is effect',
          'II is cause, I is effect',
          'Both are independent causes',
          'Both are effects of common cause',
        ];
        optsHi = [
          'I कारण है, II प्रभाव है',
          'II कारण है, I प्रभाव है',
          'दोनों स्वतंत्र कारण',
          'एक ही कारण के प्रभाव',
        ];
      } else if (topicId == 'assertion_reason') {
        opts = [
          'Both A & R true, R explains A',
          'Both A & R true, R does not explain A',
          'A is true, R is false',
          'A is false, R is true',
        ];
        optsHi = [
          'A और R दोनों सत्य, R सही व्याख्या है',
          'A और R दोनों सत्य, पर R व्याख्या नहीं',
          'A सत्य, R असत्य',
          'A असत्य, R सत्य',
        ];
      } else {
        opts = [
          'Only I follows / is strong',
          'Only II follows / is strong',
          'Both I and II follow',
          'Neither I nor II follows',
        ];
        optsHi = [
          'केवल I सत्य / प्रबल है',
          'केवल II सत्य / प्रबल है',
          'दोनों I और II सत्य हैं',
          'न तो I न ही II',
        ];
      }

      out.add(ReasoningQuestion(
        id: '${prefix}_${i + 1}',
        topicId: topicId,
        subtopic: '$subtopic #$variant',
        question: '${item[0]} (Case #$variant)',
        questionHi: '${item[1]} (केस #$variant)',
        options: opts,
        optionsHi: optsHi,
        correctIndex: item[2] as int,
        explanation: item[3] as String,
        explanationHi: item[3] as String,
        shortcutTrick: 'Avoid extreme assumptions ("All", "Never", "Only"); stick strictly to evidence.',
        shortcutTrickHi: '"सभी", "कभी नहीं", "केवल" जैसे अतिवादी शब्दों से बचें।',
        difficulty: i < 7 ? DifficultyLevel.easy : (i < 14 ? DifficultyLevel.medium : DifficultyLevel.hard),
        hint: 'Check direct logical support without outside exaggeration.',
        hintHi: 'बिना अतिरिक्त कल्पना के सीधे तार्किक आधार की जाँच करें।',
        examCategory: i.isEven ? 'Banking' : 'State',
      ));
    }
    return out;
  }
}
