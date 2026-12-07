import 'package:flutter/material.dart';

enum ReasoningCategory {
  verbal,
  logical,
  analytical,
  nonVerbal,
  mathematical,
  advanced,
}

extension ReasoningCategoryExt on ReasoningCategory {
  String get title {
    switch (this) {
      case ReasoningCategory.verbal:
        return 'Verbal Reasoning';
      case ReasoningCategory.logical:
        return 'Logical Reasoning';
      case ReasoningCategory.analytical:
        return 'Analytical Reasoning';
      case ReasoningCategory.nonVerbal:
        return 'Non-Verbal Reasoning';
      case ReasoningCategory.mathematical:
        return 'Mathematical Reasoning';
      case ReasoningCategory.advanced:
        return 'Advanced Reasoning';
    }
  }

  String get titleHi {
    switch (this) {
      case ReasoningCategory.verbal:
        return 'भाषिक तर्कशक्ति';
      case ReasoningCategory.logical:
        return 'तार्किक तर्कशक्ति';
      case ReasoningCategory.analytical:
        return 'विश्लेषणात्मक तर्कशक्ति';
      case ReasoningCategory.nonVerbal:
        return 'अभाषिक तर्कशक्ति';
      case ReasoningCategory.mathematical:
        return 'गणितीय तर्कशक्ति';
      case ReasoningCategory.advanced:
        return 'उच्च स्तरीय तर्कशक्ति';
    }
  }

  String get shortCode {
    switch (this) {
      case ReasoningCategory.verbal:
        return 'Verbal';
      case ReasoningCategory.logical:
        return 'Logical';
      case ReasoningCategory.analytical:
        return 'Analytical';
      case ReasoningCategory.nonVerbal:
        return 'Non-Verbal';
      case ReasoningCategory.mathematical:
        return 'Math';
      case ReasoningCategory.advanced:
        return 'Advanced';
    }
  }

  Color get primaryColor {
    switch (this) {
      case ReasoningCategory.verbal:
        return const Color(0xFF3B82F6);
      case ReasoningCategory.logical:
        return const Color(0xFF7C3AED);
      case ReasoningCategory.analytical:
        return const Color(0xFF0D9488);
      case ReasoningCategory.nonVerbal:
        return const Color(0xFFEA580C);
      case ReasoningCategory.mathematical:
        return const Color(0xFF2563EB);
      case ReasoningCategory.advanced:
        return const Color(0xFF9333EA);
    }
  }

  Color get lightBgColor {
    switch (this) {
      case ReasoningCategory.verbal:
        return const Color(0xFFEFF6FF);
      case ReasoningCategory.logical:
        return const Color(0xFFF5F3FF);
      case ReasoningCategory.analytical:
        return const Color(0xFFF0FDFA);
      case ReasoningCategory.nonVerbal:
        return const Color(0xFFFFF7ED);
      case ReasoningCategory.mathematical:
        return const Color(0xFFEEF2FF);
      case ReasoningCategory.advanced:
        return const Color(0xFFFAF5FF);
    }
  }

  IconData get icon {
    switch (this) {
      case ReasoningCategory.verbal:
        return Icons.spellcheck_rounded;
      case ReasoningCategory.logical:
        return Icons.psychology_rounded;
      case ReasoningCategory.analytical:
        return Icons.grid_view_rounded;
      case ReasoningCategory.nonVerbal:
        return Icons.interests_rounded;
      case ReasoningCategory.mathematical:
        return Icons.calculate_rounded;
      case ReasoningCategory.advanced:
        return Icons.bolt_rounded;
    }
  }
}

enum GameMechanic {
  syllogismLab,
  vennBuilder,
  seatingArena,
  familyTree,
  directionGrid,
  codingKeyboard,
  numberSeries,
  mirrorWater,
  dice3d,
  paperFold,
  figureStudio,
  matrixGrid,
  dragDropOrder,
  interactiveArena,
}

class ReasoningTopic {
  final String id;
  final ReasoningCategory category;
  final String title;
  final String titleHi;
  final String subtitle;
  final IconData icon;
  final GameMechanic mechanic;
  final bool isPopular;
  final List<String> examTags;

  const ReasoningTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.titleHi,
    required this.subtitle,
    required this.icon,
    required this.mechanic,
    this.isPopular = false,
    this.examTags = const ['SSC', 'Railway', 'Banking'],
  });
}

class ReasoningTopicsCatalog {
  static const List<ReasoningTopic> allTopics = [
    // A. Verbal Reasoning (14)
    ReasoningTopic(
      id: 'analogy',
      category: ReasoningCategory.verbal,
      title: 'Analogy',
      titleHi: 'सादृश्यता',
      subtitle: 'Word, letter & number relation pairs',
      icon: Icons.compare_arrows_rounded,
      mechanic: GameMechanic.interactiveArena,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'classification',
      category: ReasoningCategory.verbal,
      title: 'Classification / Odd One Out',
      titleHi: 'वर्गीकरण / विषम चुनें',
      subtitle: 'Spot the outlier among 4 items',
      icon: Icons.filter_center_focus_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'number_series',
      category: ReasoningCategory.verbal,
      title: 'Number Series',
      titleHi: 'संख्या श्रृंखला',
      subtitle: 'Decode progressive number blocks',
      icon: Icons.linear_scale_rounded,
      mechanic: GameMechanic.numberSeries,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'alphabet_series',
      category: ReasoningCategory.verbal,
      title: 'Alphabet Series',
      titleHi: 'अक्षर श्रृंखला',
      subtitle: 'Letter jumps & pattern chains',
      icon: Icons.sort_by_alpha_rounded,
      mechanic: GameMechanic.codingKeyboard,
    ),
    ReasoningTopic(
      id: 'coding_decoding',
      category: ReasoningCategory.verbal,
      title: 'Coding-Decoding',
      titleHi: 'कूटलेखन-कूटवाचन',
      subtitle: 'Interactive cipher keyboard decoder',
      icon: Icons.password_rounded,
      mechanic: GameMechanic.codingKeyboard,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'blood_relations',
      category: ReasoningCategory.verbal,
      title: 'Blood Relations',
      titleHi: 'रक्त संबंध',
      subtitle: 'Build interactive family tree links',
      icon: Icons.family_restroom_rounded,
      mechanic: GameMechanic.familyTree,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'direction_distance',
      category: ReasoningCategory.verbal,
      title: 'Direction and Distance',
      titleHi: 'दिशा और दूरी',
      subtitle: 'Navigate compass grid & shortest path',
      icon: Icons.explore_rounded,
      mechanic: GameMechanic.directionGrid,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'ranking_order',
      category: ReasoningCategory.verbal,
      title: 'Ranking and Order',
      titleHi: 'क्रम व्यवस्था',
      subtitle: 'Position & rank calculations',
      icon: Icons.format_list_numbered_rounded,
      mechanic: GameMechanic.dragDropOrder,
    ),
    ReasoningTopic(
      id: 'alphabet_test',
      category: ReasoningCategory.verbal,
      title: 'Alphabet Test',
      titleHi: 'वर्णमाला परीक्षण',
      subtitle: 'Left-right positions & letter pairs',
      icon: Icons.abc_rounded,
      mechanic: GameMechanic.codingKeyboard,
    ),
    ReasoningTopic(
      id: 'dictionary_order',
      category: ReasoningCategory.verbal,
      title: 'Dictionary Order',
      titleHi: 'शब्दकोश क्रम',
      subtitle: 'Arrange words alphabetically',
      icon: Icons.menu_book_rounded,
      mechanic: GameMechanic.dragDropOrder,
    ),
    ReasoningTopic(
      id: 'word_formation',
      category: ReasoningCategory.verbal,
      title: 'Word Formation',
      titleHi: 'शब्द निर्माण',
      subtitle: 'Form or reject words from letter pool',
      icon: Icons.text_fields_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'missing_characters',
      category: ReasoningCategory.verbal,
      title: 'Missing Characters',
      titleHi: 'लुप्त अक्षर',
      subtitle: 'Find missing letters/numbers in cells',
      icon: Icons.grid_3x3_rounded,
      mechanic: GameMechanic.matrixGrid,
    ),
    ReasoningTopic(
      id: 'mathematical_operations',
      category: ReasoningCategory.verbal,
      title: 'Mathematical Operations',
      titleHi: 'गणितीय संक्रियाएँ',
      subtitle: 'BODMAS with symbol swaps',
      icon: Icons.functions_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'letter_number_puzzles',
      category: ReasoningCategory.verbal,
      title: 'Letter and Number Puzzles',
      titleHi: 'अक्षर और संख्या पहेली',
      subtitle: 'Alphanumeric matrix challenges',
      icon: Icons.extension_rounded,
      mechanic: GameMechanic.matrixGrid,
    ),

    // B. Logical Reasoning (12)
    ReasoningTopic(
      id: 'syllogism',
      category: ReasoningCategory.logical,
      title: 'Syllogism',
      titleHi: 'न्याय निगमन',
      subtitle: 'Animated Venn & statement-conclusion lab',
      icon: Icons.workspaces_rounded,
      mechanic: GameMechanic.syllogismLab,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'venn_diagram',
      category: ReasoningCategory.logical,
      title: 'Venn Diagram',
      titleHi: 'वेन आरेख',
      subtitle: 'Drag & arrange overlapping set circles',
      icon: Icons.bubble_chart_rounded,
      mechanic: GameMechanic.vennBuilder,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'statement_conclusion',
      category: ReasoningCategory.logical,
      title: 'Statement and Conclusion',
      titleHi: 'कथन और निष्कर्ष',
      subtitle: 'Validate deductive conclusions',
      icon: Icons.fact_check_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'statement_assumption',
      category: ReasoningCategory.logical,
      title: 'Statement and Assumption',
      titleHi: 'कथन और पूर्वधारणा',
      subtitle: 'Identify implicit assumptions',
      icon: Icons.lightbulb_outline_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'statement_argument',
      category: ReasoningCategory.logical,
      title: 'Statement and Argument',
      titleHi: 'कथन और तर्क',
      subtitle: 'Distinguish strong vs weak arguments',
      icon: Icons.balance_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'cause_effect',
      category: ReasoningCategory.logical,
      title: 'Cause and Effect',
      titleHi: 'कारण और प्रभाव',
      subtitle: 'Link root causes to outcomes',
      icon: Icons.call_split_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'course_of_action',
      category: ReasoningCategory.logical,
      title: 'Course of Action',
      titleHi: 'कार्यवाही',
      subtitle: 'Choose practical administrative steps',
      icon: Icons.alt_route_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'assertion_reason',
      category: ReasoningCategory.logical,
      title: 'Assertion and Reason',
      titleHi: 'अभिकथन और कारण',
      subtitle: 'Evaluate A & R truth and causality',
      icon: Icons.rule_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'logical_sequence',
      category: ReasoningCategory.logical,
      title: 'Logical Sequence',
      titleHi: 'तार्किक क्रम',
      subtitle: 'Order real-world events logically',
      icon: Icons.reorder_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'decision_making',
      category: ReasoningCategory.logical,
      title: 'Decision Making',
      titleHi: 'निर्णय लेना',
      subtitle: 'Eligibility rules & candidate screening',
      icon: Icons.gavel_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'inference_questions',
      category: ReasoningCategory.logical,
      title: 'Inference Based Questions',
      titleHi: 'अनुमान आधारित प्रश्न',
      subtitle: 'Draw definite inferences from passages',
      icon: Icons.analytics_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'critical_reasoning',
      category: ReasoningCategory.logical,
      title: 'Critical Reasoning',
      titleHi: 'आलोचनात्मक तर्क',
      subtitle: 'Strengthen, weaken & paradox analysis',
      icon: Icons.psychology_alt_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),

    // C. Analytical Reasoning (11)
    ReasoningTopic(
      id: 'seating_arrangement',
      category: ReasoningCategory.analytical,
      title: 'Seating Arrangement',
      titleHi: 'बैठक व्यवस्था',
      subtitle: 'Drag & place people in seat slots',
      icon: Icons.event_seat_rounded,
      mechanic: GameMechanic.seatingArena,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'linear_arrangement',
      category: ReasoningCategory.analytical,
      title: 'Linear Arrangement',
      titleHi: 'रेखीय व्यवस्था',
      subtitle: 'North/South row seat puzzles',
      icon: Icons.view_column_rounded,
      mechanic: GameMechanic.seatingArena,
    ),
    ReasoningTopic(
      id: 'circular_arrangement',
      category: ReasoningCategory.analytical,
      title: 'Circular Arrangement',
      titleHi: 'वृत्ताकार व्यवस्था',
      subtitle: 'Round-table inward/outward seating',
      icon: Icons.donut_large_rounded,
      mechanic: GameMechanic.seatingArena,
    ),
    ReasoningTopic(
      id: 'floor_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Floor-Based Puzzles',
      titleHi: 'मंजिल आधारित पहेली',
      subtitle: 'Assign residents across building floors',
      icon: Icons.apartment_rounded,
      mechanic: GameMechanic.seatingArena,
    ),
    ReasoningTopic(
      id: 'box_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Box-Based Puzzles',
      titleHi: 'बॉक्स आधारित पहेली',
      subtitle: 'Stack vertical boxes by clues',
      icon: Icons.inventory_2_rounded,
      mechanic: GameMechanic.seatingArena,
    ),
    ReasoningTopic(
      id: 'scheduling_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Scheduling Puzzles',
      titleHi: 'समय-सारणी पहेली',
      subtitle: 'Days, months & time slot planning',
      icon: Icons.calendar_month_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'comparison_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Comparison Puzzles',
      titleHi: 'तुलनात्मक पहेली',
      subtitle: 'Height, weight, marks & age ordering',
      icon: Icons.leaderboard_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'tabulation_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Tabulation Puzzles',
      titleHi: 'सारणीबद्ध पहेली',
      subtitle: 'Multi-attribute grid deduction',
      icon: Icons.table_chart_rounded,
      mechanic: GameMechanic.matrixGrid,
    ),
    ReasoningTopic(
      id: 'grouping_selection',
      category: ReasoningCategory.analytical,
      title: 'Grouping and Selection',
      titleHi: 'समूहीकरण और चयन',
      subtitle: 'Form teams under constraint rules',
      icon: Icons.groups_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'matching_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Matching Puzzles',
      titleHi: 'मिलान पहेली',
      subtitle: 'Pair people with cities & professions',
      icon: Icons.join_inner_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'family_tree_puzzles',
      category: ReasoningCategory.analytical,
      title: 'Family Tree Puzzles',
      titleHi: 'वंश वृक्ष पहेली',
      subtitle: 'Multi-generation family puzzle builder',
      icon: Icons.account_tree_rounded,
      mechanic: GameMechanic.familyTree,
    ),

    // D. Non-Verbal Reasoning (15)
    ReasoningTopic(
      id: 'mirror_images',
      category: ReasoningCategory.nonVerbal,
      title: 'Mirror Images',
      titleHi: 'दर्पण प्रतिबिंब',
      subtitle: 'Horizontal reflection visual studio',
      icon: Icons.flip_rounded,
      mechanic: GameMechanic.mirrorWater,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'water_images',
      category: ReasoningCategory.nonVerbal,
      title: 'Water Images',
      titleHi: 'जल प्रतिबिंब',
      subtitle: 'Vertical inversion shape matcher',
      icon: Icons.water_rounded,
      mechanic: GameMechanic.mirrorWater,
    ),
    ReasoningTopic(
      id: 'paper_folding',
      category: ReasoningCategory.nonVerbal,
      title: 'Paper Folding',
      titleHi: 'कागज मोड़ना',
      subtitle: 'Step-by-step animated crease predictor',
      icon: Icons.layers_rounded,
      mechanic: GameMechanic.paperFold,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'paper_cutting',
      category: ReasoningCategory.nonVerbal,
      title: 'Paper Cutting',
      titleHi: 'कागज काटना',
      subtitle: 'Predict unfolded punch-hole patterns',
      icon: Icons.content_cut_rounded,
      mechanic: GameMechanic.paperFold,
    ),
    ReasoningTopic(
      id: 'embedded_figures',
      category: ReasoningCategory.nonVerbal,
      title: 'Embedded Figures',
      titleHi: 'सन्निहित आकृतियाँ',
      subtitle: 'Find hidden target shape inside figure',
      icon: Icons.find_in_page_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'figure_completion',
      category: ReasoningCategory.nonVerbal,
      title: 'Figure Completion',
      titleHi: 'आकृति पूर्ण करना',
      subtitle: 'Complete missing quadrant visually',
      icon: Icons.dashboard_customize_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'figure_classification',
      category: ReasoningCategory.nonVerbal,
      title: 'Figure Classification',
      titleHi: 'आकृति वर्गीकरण',
      subtitle: 'Pick the odd visual figure',
      icon: Icons.category_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'figure_series',
      category: ReasoningCategory.nonVerbal,
      title: 'Figure Series',
      titleHi: 'आकृति श्रृंखला',
      subtitle: 'Track shape rotation & step shifts',
      icon: Icons.animation_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'figure_analogy',
      category: ReasoningCategory.nonVerbal,
      title: 'Figure Analogy',
      titleHi: 'आकृति सादृश्यता',
      subtitle: 'Visual transformation A:B :: C:?',
      icon: Icons.auto_awesome_mosaic_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'pattern_completion',
      category: ReasoningCategory.nonVerbal,
      title: 'Pattern Completion',
      titleHi: 'पैटर्न पूर्णता',
      subtitle: '2x2 & 3x3 visual matrix completion',
      icon: Icons.pattern_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'counting_triangles',
      category: ReasoningCategory.nonVerbal,
      title: 'Counting Triangles',
      titleHi: 'त्रिभुज गिनना',
      subtitle: 'Count embedded triangles fast with tricks',
      icon: Icons.change_history_rounded,
      mechanic: GameMechanic.figureStudio,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'counting_squares',
      category: ReasoningCategory.nonVerbal,
      title: 'Counting Squares',
      titleHi: 'वर्ग गिनना',
      subtitle: 'Count squares & rectangles in grids',
      icon: Icons.crop_square_rounded,
      mechanic: GameMechanic.figureStudio,
    ),
    ReasoningTopic(
      id: 'cube_dice',
      category: ReasoningCategory.nonVerbal,
      title: 'Cube and Dice',
      titleHi: 'घन और पासा',
      subtitle: 'Rotate 3D dice & solve painted cubes',
      icon: Icons.casino_rounded,
      mechanic: GameMechanic.dice3d,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'dice_rotation',
      category: ReasoningCategory.nonVerbal,
      title: 'Dice Rotation',
      titleHi: 'पासा घूर्णन',
      subtitle: 'Interactive 3D face opposite finder',
      icon: Icons.threesixty_rounded,
      mechanic: GameMechanic.dice3d,
    ),
    ReasoningTopic(
      id: 'visualization_3d',
      category: ReasoningCategory.nonVerbal,
      title: '3D Visualization',
      titleHi: '3D दृश्य तर्क',
      subtitle: 'Cube nets, blocks & spatial views',
      icon: Icons.view_in_ar_rounded,
      mechanic: GameMechanic.dice3d,
    ),

    // E. Mathematical Reasoning (9)
    ReasoningTopic(
      id: 'missing_number',
      category: ReasoningCategory.mathematical,
      title: 'Missing Number',
      titleHi: 'लुप्त संख्या',
      subtitle: 'Solve numeric triangles & circles',
      icon: Icons.pin_rounded,
      mechanic: GameMechanic.numberSeries,
    ),
    ReasoningTopic(
      id: 'number_puzzles',
      category: ReasoningCategory.mathematical,
      title: 'Number Puzzles',
      titleHi: 'संख्या पहेलियाँ',
      subtitle: 'Logic-driven number grids & pyramids',
      icon: Icons.tag_rounded,
      mechanic: GameMechanic.matrixGrid,
    ),
    ReasoningTopic(
      id: 'mathematical_series',
      category: ReasoningCategory.mathematical,
      title: 'Mathematical Series',
      titleHi: 'गणितीय श्रृंखला',
      subtitle: 'Squares, cubes, primes & alternating gaps',
      icon: Icons.timeline_rounded,
      mechanic: GameMechanic.numberSeries,
    ),
    ReasoningTopic(
      id: 'operator_replacement',
      category: ReasoningCategory.mathematical,
      title: 'Operator Replacement',
      titleHi: 'चिह्न प्रतिस्थापन',
      subtitle: 'Swap signs to satisfy equations',
      icon: Icons.swap_horiz_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'equation_balancing',
      category: ReasoningCategory.mathematical,
      title: 'Equation Balancing',
      titleHi: 'समीकरण संतुलन',
      subtitle: 'Insert correct signs between numbers',
      icon: Icons.drag_handle_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'arithmetic_reasoning',
      category: ReasoningCategory.mathematical,
      title: 'Arithmetic Reasoning',
      titleHi: 'अंकगणितीय तर्क',
      subtitle: 'Ages, heads-legs, handshakes & coins',
      icon: Icons.calculate_outlined,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'number_matrix',
      category: ReasoningCategory.mathematical,
      title: 'Number Matrix',
      titleHi: 'संख्या मैट्रिक्स',
      subtitle: 'Row & column rule discovery',
      icon: Icons.apps_rounded,
      mechanic: GameMechanic.matrixGrid,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'magic_square',
      category: ReasoningCategory.mathematical,
      title: 'Magic Square',
      titleHi: 'जादुई वर्ग',
      subtitle: 'Equal row, column & diagonal sums',
      icon: Icons.grid_on_rounded,
      mechanic: GameMechanic.matrixGrid,
    ),
    ReasoningTopic(
      id: 'mathematical_symbols',
      category: ReasoningCategory.mathematical,
      title: 'Mathematical Symbols',
      titleHi: 'गणितीय प्रतीक',
      subtitle: 'Coded inequality & symbol operators',
      icon: Icons.code_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),

    // F. Advanced Reasoning (9)
    ReasoningTopic(
      id: 'data_sufficiency',
      category: ReasoningCategory.advanced,
      title: 'Data Sufficiency',
      titleHi: 'डेटा पर्याप्तता',
      subtitle: 'Test if Statement I, II or both suffice',
      icon: Icons.checklist_rounded,
      mechanic: GameMechanic.interactiveArena,
      examTags: ['Banking', 'SSC', 'State'],
    ),
    ReasoningTopic(
      id: 'input_output',
      category: ReasoningCategory.advanced,
      title: 'Input-Output',
      titleHi: 'इनपुट-आउटपुट',
      subtitle: 'Machine arrangement step tracker',
      icon: Icons.memory_rounded,
      mechanic: GameMechanic.interactiveArena,
      examTags: ['Banking', 'Police', 'SSC'],
    ),
    ReasoningTopic(
      id: 'puzzle_test',
      category: ReasoningCategory.advanced,
      title: 'Puzzle Test',
      titleHi: 'पहेली परीक्षण',
      subtitle: 'Mixed logic clues & deduction grid',
      icon: Icons.extension_outlined,
      mechanic: GameMechanic.seatingArena,
    ),
    ReasoningTopic(
      id: 'calendar',
      category: ReasoningCategory.advanced,
      title: 'Calendar',
      titleHi: 'कैलेंडर',
      subtitle: 'Odd days, leap years & weekday finder',
      icon: Icons.today_rounded,
      mechanic: GameMechanic.interactiveArena,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'clock',
      category: ReasoningCategory.advanced,
      title: 'Clock',
      titleHi: 'घड़ी',
      subtitle: 'Hour-minute angles, mirror & gain/loss',
      icon: Icons.schedule_rounded,
      mechanic: GameMechanic.interactiveArena,
      isPopular: true,
    ),
    ReasoningTopic(
      id: 'conditional_reasoning',
      category: ReasoningCategory.advanced,
      title: 'Conditional Reasoning',
      titleHi: 'सशर्त तर्क',
      subtitle: 'If-then, either-or & contrapositives',
      icon: Icons.fork_right_rounded,
      mechanic: GameMechanic.interactiveArena,
    ),
    ReasoningTopic(
      id: 'logical_deduction',
      category: ReasoningCategory.advanced,
      title: 'Logical Deduction',
      titleHi: 'तार्किक निगमन',
      subtitle: 'Multi-premise formal deduction',
      icon: Icons.schema_rounded,
      mechanic: GameMechanic.syllogismLab,
    ),
    ReasoningTopic(
      id: 'complex_seating',
      category: ReasoningCategory.advanced,
      title: 'Complex Seating Arrangement',
      titleHi: 'जटिल बैठक व्यवस्था',
      subtitle: '2-row, square & profession seating',
      icon: Icons.table_restaurant_rounded,
      mechanic: GameMechanic.seatingArena,
      examTags: ['Banking', 'SSC'],
    ),
    ReasoningTopic(
      id: 'multi_variable_puzzles',
      category: ReasoningCategory.advanced,
      title: 'Multi-Variable Puzzles',
      titleHi: 'बहु-चर पहेलियाँ',
      subtitle: '3+ parameter constraint solver',
      icon: Icons.hub_rounded,
      mechanic: GameMechanic.matrixGrid,
      examTags: ['Banking', 'State'],
    ),
  ];

  static ReasoningTopic? findById(String id) {
    for (final t in allTopics) {
      if (t.id == id) return t;
    }
    return null;
  }

  static ReasoningTopic? findByNameOrId(String raw) {
    final q = raw.trim().toLowerCase();
    for (final t in allTopics) {
      if (t.id.toLowerCase() == q ||
          t.title.toLowerCase() == q ||
          t.titleHi.toLowerCase() == q) {
        return t;
      }
    }
    for (final t in allTopics) {
      if (t.title.toLowerCase().contains(q) || q.contains(t.id.replaceAll('_', ' '))) {
        return t;
      }
    }
    return null;
  }

  static List<ReasoningTopic> byCategory(ReasoningCategory category) =>
      allTopics.where((t) => t.category == category).toList();

  static List<ReasoningTopic> get popularTopics =>
      allTopics.where((t) => t.isPopular).toList();
}
