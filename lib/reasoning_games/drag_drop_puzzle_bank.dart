import 'package:flutter/material.dart';
import '../reasoning_models/reasoning_question.dart';

enum DragDropGameType {
  rankSorter,
  categoryBuckets,
  equationBuilder,
  pairMatcher,
}

extension DragDropGameTypeExt on DragDropGameType {
  String get id => 'dd_$name';

  String get title {
    switch (this) {
      case DragDropGameType.rankSorter:
        return 'Rank & Sequence Sorter';
      case DragDropGameType.categoryBuckets:
        return 'Category Bucket Sorter';
      case DragDropGameType.equationBuilder:
        return 'BODMAS Operator Builder';
      case DragDropGameType.pairMatcher:
        return 'Pair & Code Matcher';
    }
  }

  String get titleHi {
    switch (this) {
      case DragDropGameType.rankSorter:
        return 'क्रम और रैंकिंग सॉर्टर';
      case DragDropGameType.categoryBuckets:
        return 'वर्गीकरण बकेट सॉर्टर';
      case DragDropGameType.equationBuilder:
        return 'समीकरण ऑपरेटर बिल्डर';
      case DragDropGameType.pairMatcher:
        return 'जोड़ी और कोडिंग मिलान';
    }
  }

  String get subtitle {
    switch (this) {
      case DragDropGameType.rankSorter:
        return 'Drag cards into the exact logical or rank order';
      case DragDropGameType.categoryBuckets:
        return 'Drag & classify items into the right reasoning buckets';
      case DragDropGameType.equationBuilder:
        return 'Drop +, -, ×, ÷ tiles to balance target equations';
      case DragDropGameType.pairMatcher:
        return 'Drag & lock matching codes, capitals & analogies';
    }
  }

  IconData get icon {
    switch (this) {
      case DragDropGameType.rankSorter:
        return Icons.swap_vert_circle_rounded;
      case DragDropGameType.categoryBuckets:
        return Icons.move_to_inbox_rounded;
      case DragDropGameType.equationBuilder:
        return Icons.calculate_rounded;
      case DragDropGameType.pairMatcher:
        return Icons.join_inner_rounded;
    }
  }

  Color get color {
    switch (this) {
      case DragDropGameType.rankSorter:
        return const Color(0xFF2563EB);
      case DragDropGameType.categoryBuckets:
        return const Color(0xFF0D9488);
      case DragDropGameType.equationBuilder:
        return const Color(0xFFEA580C);
      case DragDropGameType.pairMatcher:
        return const Color(0xFF7C3AED);
    }
  }
}

class DragDropRound {
  final String id;
  final DragDropGameType type;
  final String prompt;
  final String promptHi;
  final String hint;
  final String explanation;
  // rankSorter: orderedItems is correct order 0..n-1
  final List<String> orderedItems;
  // categoryBuckets: bucketNames & itemToBucket map
  final List<String> bucketNames;
  final Map<String, String> itemToBucket;
  // equationBuilder: numbers list (len = operators + 1), targetValue, availableOperators
  final List<int> numbers;
  final int targetValue;
  final List<String> validOperatorsHint;
  // pairMatcher: left -> right correct map
  final Map<String, String> pairs;

  const DragDropRound({
    required this.id,
    required this.type,
    required this.prompt,
    required this.promptHi,
    required this.hint,
    required this.explanation,
    this.orderedItems = const [],
    this.bucketNames = const [],
    this.itemToBucket = const {},
    this.numbers = const [],
    this.targetValue = 0,
    this.validOperatorsHint = const [],
    this.pairs = const {},
  });

  String localizedPrompt(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.english:
        return prompt;
      case AppLanguage.hindi:
        return promptHi;
      case AppLanguage.bilingual:
        return '$prompt\n$promptHi';
    }
  }
}

class DragDropPuzzleBank {
  static List<DragDropRound> roundsFor(DragDropGameType type) {
    switch (type) {
      case DragDropGameType.rankSorter:
        return _rankRounds;
      case DragDropGameType.categoryBuckets:
        return _bucketRounds;
      case DragDropGameType.equationBuilder:
        return _equationRounds;
      case DragDropGameType.pairMatcher:
        return _pairRounds;
    }
  }

  static const List<DragDropRound> _rankRounds = [
    DragDropRound(
      id: 'dd_rank_1',
      type: DragDropGameType.rankSorter,
      prompt: 'Arrange the life cycle stages in logical order (1st to 5th):',
      promptHi: 'जीवन चक्र के चरणों को तार्किक क्रम (1 से 5) में व्यवस्थित करें:',
      hint: 'Start from the smallest beginning stage and grow step by step.',
      explanation: 'Logical sequence: Seed → Plant → Tree → Flower → Fruit.',
      orderedItems: ['Seed', 'Plant', 'Tree', 'Flower', 'Fruit'],
    ),
    DragDropRound(
      id: 'dd_rank_2',
      type: DragDropGameType.rankSorter,
      prompt: 'Height Puzzle: Ravi is taller than Aman. Neha is taller than Ravi. Sohan is shorter than Aman. Order Tallest → Shortest:',
      promptHi: 'ऊँचाई पहेली: रवि अमन से लंबा है। नेहा रवि से लंबी है। सोहन अमन से छोटा है। सबसे लंबा → सबसे छोटा क्रम लगाएं:',
      hint: 'Neha > Ravi > Aman, and Aman > Sohan.',
      explanation: 'Combining comparisons gives Neha > Ravi > Aman > Sohan.',
      orderedItems: ['Neha', 'Ravi', 'Aman', 'Sohan'],
    ),
    DragDropRound(
      id: 'dd_rank_3',
      type: DragDropGameType.rankSorter,
      prompt: 'Arrange these words in English Dictionary Order (1st to 4th):',
      promptHi: 'इन शब्दों को अंग्रेजी शब्दकोश क्रम (1 से 4) में लगाएं:',
      hint: 'All start with "Pri-"; compare the 4th and 5th letters!',
      explanation: 'Price (c) < Pride (d) < Prime (m) < Print (n).',
      orderedItems: ['Price', 'Pride', 'Prime', 'Print'],
    ),
    DragDropRound(
      id: 'dd_rank_4',
      type: DragDropGameType.rankSorter,
      prompt: 'Arrange military/police ranks from Junior to Senior (1st to 4th):',
      promptHi: 'पुलिस रैंक को कनिष्ठ से वरिष्ठ क्रम (1 से 4) में लगाएं:',
      hint: 'Constable is entry level; SP is the highest among these four.',
      explanation: 'Ascending hierarchy: Constable → Sub-Inspector → Inspector → SP.',
      orderedItems: ['Constable', 'Sub-Inspector', 'Inspector', 'SP'],
    ),
    DragDropRound(
      id: 'dd_rank_5',
      type: DragDropGameType.rankSorter,
      prompt: 'Order the steps from Raw Material to Book Reading (1st to 5th):',
      promptHi: 'कच्चे माल से पुस्तक पढ़ने तक के चरणों को क्रम (1 से 5) में लगाएं:',
      hint: 'Wood turns into pulp, then paper, then printing.',
      explanation: 'Sequence: Wood → Pulp → Paper → Printing → Book.',
      orderedItems: ['Wood', 'Pulp', 'Paper', 'Printing', 'Book'],
    ),
  ];

  static const List<DragDropRound> _bucketRounds = [
    DragDropRound(
      id: 'dd_cat_1',
      type: DragDropGameType.categoryBuckets,
      prompt: 'Sort each number into the correct bucket (Prime Numbers vs Perfect Squares):',
      promptHi: 'प्रत्येक संख्या को सही बकेट (अभाज्य संख्या बनाम पूर्ण वर्ग) में डालें:',
      hint: 'Prime numbers have exactly 2 factors (1 and itself).',
      explanation: 'Primes: 11, 17, 23. Perfect Squares: 16 (4²), 25 (5²), 49 (7²).',
      bucketNames: ['Prime Numbers', 'Perfect Squares'],
      itemToBucket: {
        '11': 'Prime Numbers',
        '16': 'Perfect Squares',
        '17': 'Prime Numbers',
        '25': 'Perfect Squares',
        '23': 'Prime Numbers',
        '49': 'Perfect Squares',
      },
    ),
    DragDropRound(
      id: 'dd_cat_2',
      type: DragDropGameType.categoryBuckets,
      prompt: 'Classify into Hardware vs Software:',
      promptHi: 'हार्डवेयर और सॉफ्टवेयर में वर्गीकृत करें:',
      hint: 'Physical parts you can touch are Hardware; programs/OS are Software.',
      explanation: 'Hardware: Keyboard, Monitor, SSD. Software: Linux, Compiler, Browser.',
      bucketNames: ['Hardware', 'Software'],
      itemToBucket: {
        'Keyboard': 'Hardware',
        'Linux': 'Software',
        'Monitor': 'Hardware',
        'Compiler': 'Software',
        'SSD': 'Hardware',
        'Browser': 'Software',
      },
    ),
    DragDropRound(
      id: 'dd_cat_3',
      type: DragDropGameType.categoryBuckets,
      prompt: 'Statement: "All Pens are Books. Some Books are Bags." Sort Conclusions:',
      promptHi: 'कथन: "सभी पेन किताबें हैं। कुछ किताबें बैग हैं।" निष्कर्षों को वर्गीकृत करें:',
      hint: 'Can we be 100% sure about Pens and Bags?',
      explanation: 'All Pens inside Books means "Some Books are Pens" & "No Pen is non-Book" are valid; Pen–Bag links are uncertain.',
      bucketNames: ['Valid Conclusion', 'Does Not Follow'],
      itemToBucket: {
        'Some Books are Pens': 'Valid Conclusion',
        'All Books are Pens': 'Does Not Follow',
        'Some Bags are Books': 'Valid Conclusion',
        'All Pens are Bags': 'Does Not Follow',
        'No Pen is Bag': 'Does Not Follow',
      },
    ),
    DragDropRound(
      id: 'dd_cat_4',
      type: DragDropGameType.categoryBuckets,
      prompt: 'Sort into 3 Logical Groups: Metals, Gases, Planets:',
      promptHi: '3 तार्किक समूहों में वर्गीकृत करें: धातु, गैस, ग्रह:',
      hint: 'Think of periodic elements vs solar system bodies.',
      explanation: 'Metals: Copper, Iron. Gases: Oxygen, Nitrogen. Planets: Mars, Saturn.',
      bucketNames: ['Metals', 'Gases', 'Planets'],
      itemToBucket: {
        'Copper': 'Metals',
        'Oxygen': 'Gases',
        'Mars': 'Planets',
        'Iron': 'Metals',
        'Nitrogen': 'Gases',
        'Saturn': 'Planets',
      },
    ),
    DragDropRound(
      id: 'dd_cat_5',
      type: DragDropGameType.categoryBuckets,
      prompt: 'Sort Blood Relations by Gender (Male vs Female):',
      promptHi: 'रक्त संबंधों को लिंग के अनुसार (पुरुष बनाम महिला) वर्गीकृत करें:',
      hint: 'Check each relationship title carefully.',
      explanation: 'Male: Uncle, Nephew, Grandfather. Female: Aunt, Niece, Sister-in-law.',
      bucketNames: ['Male', 'Female'],
      itemToBucket: {
        'Uncle': 'Male',
        'Niece': 'Female',
        'Nephew': 'Male',
        'Aunt': 'Female',
        'Grandfather': 'Male',
        'Sister-in-law': 'Female',
      },
    ),
  ];

  static const List<DragDropRound> _equationRounds = [
    DragDropRound(
      id: 'dd_eq_1',
      type: DragDropGameType.equationBuilder,
      prompt: 'Drag operators into the boxes to make the equation true:',
      promptHi: 'समीकरण को सही बनाने के लिए बॉक्स में चिह्न (+, -, ×, ÷) ड्रैग करें:',
      hint: 'Remember BODMAS: ÷ and × happen before + and -!',
      explanation: '12 ÷ 4 + 3 = 3 + 3 = 6.',
      numbers: [12, 4, 3],
      targetValue: 6,
      validOperatorsHint: ['÷', '+'],
    ),
    DragDropRound(
      id: 'dd_eq_2',
      type: DragDropGameType.equationBuilder,
      prompt: 'Drop operators to reach the target value 20:',
      promptHi: 'लक्ष्य मान 20 प्राप्त करने के लिए ऑपरेटर ड्रैग करें:',
      hint: 'Multiply first to get close to 20, then adjust!',
      explanation: '5 × 4 + 2 - 2 = 20 (or 5 × 4 × 2 ÷ 2 = 20).',
      numbers: [5, 4, 2, 2],
      targetValue: 20,
      validOperatorsHint: ['×', '+', '-'],
    ),
    DragDropRound(
      id: 'dd_eq_3',
      type: DragDropGameType.equationBuilder,
      prompt: 'Balance this SSC equation to equal 19:',
      promptHi: '19 के बराबर करने के लिए इस SSC समीकरण को संतुलित करें:',
      hint: 'Try multiplying 6 and 3 first.',
      explanation: '6 × 3 + 4 - 3 = 18 + 4 - 3 = 19.',
      numbers: [6, 3, 4, 3],
      targetValue: 19,
      validOperatorsHint: ['×', '+', '-'],
    ),
    DragDropRound(
      id: 'dd_eq_4',
      type: DragDropGameType.equationBuilder,
      prompt: 'Use BODMAS! Drop operators to make the equation equal 15:',
      promptHi: 'BODMAS का प्रयोग करें! समीकरण को 15 के बराबर बनाएं:',
      hint: 'Divide 24 by 6 first to get 4.',
      explanation: '24 ÷ 6 + 11 = 4 + 11 = 15.',
      numbers: [24, 6, 11],
      targetValue: 15,
      validOperatorsHint: ['÷', '+'],
    ),
    DragDropRound(
      id: 'dd_eq_5',
      type: DragDropGameType.equationBuilder,
      prompt: 'Reach target 25 using BODMAS rules:',
      promptHi: 'BODMAS नियमों का उपयोग करके लक्ष्य 25 प्राप्त करें:',
      hint: 'Try 18 ÷ 2 = 9, then add 4 × 4 = 16!',
      explanation: '18 ÷ 2 + 4 × 4 = 9 + 16 = 25.',
      numbers: [18, 2, 4, 4],
      targetValue: 25,
      validOperatorsHint: ['÷', '+', '×'],
    ),
  ];

  static const List<DragDropRound> _pairRounds = [
    DragDropRound(
      id: 'dd_pair_1',
      type: DragDropGameType.pairMatcher,
      prompt: 'Drag each +1 Shift Cipher Code onto its matching Word:',
      promptHi: 'प्रत्येक +1 शिफ्ट कोड को उसके सही शब्द पर ड्रैग करें:',
      hint: 'Shift each letter forward by +1 (A→B, B→C...).',
      explanation: 'CAT → DBU, DOG → EPH, PEN → QFO, SUN → TVO.',
      pairs: {
        'CAT': 'DBU',
        'DOG': 'EPH',
        'PEN': 'QFO',
        'SUN': 'TVO',
      },
    ),
    DragDropRound(
      id: 'dd_pair_2',
      type: DragDropGameType.pairMatcher,
      prompt: 'Match each Country to its Capital (Analogy Match):',
      promptHi: 'प्रत्येक देश को उसकी राजधानी से मिलाएं:',
      hint: 'Classic SSC GK-Reasoning analogy pairs.',
      explanation: 'Japan–Tokyo, France–Paris, Egypt–Cairo, Canada–Ottawa.',
      pairs: {
        'Japan': 'Tokyo',
        'France': 'Paris',
        'Egypt': 'Cairo',
        'Canada': 'Ottawa',
      },
    ),
    DragDropRound(
      id: 'dd_pair_3',
      type: DragDropGameType.pairMatcher,
      prompt: 'Match each Number to its Cube (n → n³):',
      promptHi: 'प्रत्येक संख्या को उसके घन (n → n³) से मिलाएं:',
      hint: 'Memorize cubes up to 10 for Number Series speed!',
      explanation: '3³ = 27, 4³ = 64, 5³ = 125, 6³ = 216.',
      pairs: {
        '3': '27',
        '4': '64',
        '5': '125',
        '6': '216',
      },
    ),
    DragDropRound(
      id: 'dd_pair_4',
      type: DragDropGameType.pairMatcher,
      prompt: 'Match each Quantity to its Measuring Instrument:',
      promptHi: 'प्रत्येक राशि को उसके मापक यंत्र से मिलाएं:',
      hint: 'Think of Physics & General Science analogies.',
      explanation: 'Temp→Thermometer, Current→Ammeter, Pressure→Barometer, Earthquake→Seismograph.',
      pairs: {
        'Temperature': 'Thermometer',
        'Electric Current': 'Ammeter',
        'Air Pressure': 'Barometer',
        'Earthquake': 'Seismograph',
      },
    ),
    DragDropRound(
      id: 'dd_pair_5',
      type: DragDropGameType.pairMatcher,
      prompt: 'Match each Animal to its Group / Collective Noun:',
      promptHi: 'प्रत्येक जानवर को उसके समूह नाम से मिलाएं:',
      hint: 'Lions live in a Pride; Fish swim in a School.',
      explanation: 'Lion→Pride, Wolf→Pack, Fish→School, Bee→Swarm.',
      pairs: {
        'Lion': 'Pride',
        'Wolf': 'Pack',
        'Fish': 'School',
        'Bee': 'Swarm',
      },
    ),
  ];
}
