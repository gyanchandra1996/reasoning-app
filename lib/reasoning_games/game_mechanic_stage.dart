import 'package:flutter/material.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_widgets/interactive_coding_keyboard.dart';
import '../reasoning_widgets/interactive_direction_grid.dart';
import '../reasoning_widgets/interactive_drag_order.dart';
import '../reasoning_widgets/interactive_family_tree.dart';
import '../reasoning_widgets/interactive_nonverbal_studios.dart';
import '../reasoning_widgets/interactive_number_matrix_widgets.dart';
import '../reasoning_widgets/interactive_seating_arena.dart';
import '../reasoning_widgets/interactive_syllogism_lab.dart';
import '../reasoning_widgets/interactive_venn_builder.dart';

class GameMechanicStage extends StatelessWidget {
  final ReasoningQuestion question;
  final ReasoningTopic topic;
  final bool showHint;
  final bool isSubmitted;
  final ValueChanged<String>? onCipherTyped;

  const GameMechanicStage({
    super.key,
    required this.question,
    required this.topic,
    required this.showHint,
    required this.isSubmitted,
    this.onCipherTyped,
  });

  @override
  Widget build(BuildContext context) {
    final spec = question.figureSpec;
    final mechanic = question.mechanicOverride ?? topic.mechanic;
    final specType = spec?['type']?.toString() ?? '';

    if (specType == 'syllogism' || mechanic == GameMechanic.syllogismLab) {
      final statements = (spec?['statements'] as List?)?.map((e) => '$e').toList() ??
          [question.question];
      final conclusions =
          (spec?['conclusions'] as List?)?.map((e) => '$e').toList() ?? const [];
      final sets = (spec?['sets'] as List?)?.map((e) => '$e').toList() ??
          const ['Set A', 'Set B', 'Set C'];
      final relation = spec?['relation']?.toString() ?? 'nested';
      return InteractiveSyllogismLab(
        statements: statements,
        conclusions: conclusions,
        sets: sets,
        relation: relation,
        showValidation: isSubmitted,
      );
    }

    if (specType == 'venn' || mechanic == GameMechanic.vennBuilder) {
      final sets = (spec?['sets'] as List?)?.map((e) => '$e').toList() ??
          const ['Group A', 'Group B', 'Group C'];
      final expectedMode = spec?['expectedMode']?.toString() ?? 'subset_overlap';
      return InteractiveVennBuilder(sets: sets, expectedMode: expectedMode);
    }

    if (specType == 'seating' || mechanic == GameMechanic.seatingArena) {
      final layout = spec?['layout']?.toString() ??
          (topic.id.contains('circular') ? 'circular' : 'linear');
      final people = (spec?['people'] as List?)?.map((e) => '$e').toList() ??
          const ['A', 'B', 'C', 'D'];
      final clues = (spec?['clues'] as List?)?.map((e) => '$e').toList() ?? const [];
      final arrangement =
          (spec?['correctArrangement'] as List?)?.map((e) => '$e').toList() ?? people;
      return InteractiveSeatingArena(
        layout: layout,
        people: people,
        clues: clues,
        correctArrangement: arrangement,
      );
    }

    if (specType == 'family_tree' || mechanic == GameMechanic.familyTree) {
      final nodes = (spec?['nodes'] as List?)?.map((e) => '$e').toList() ??
          const ['Gen 1', 'Gen 2', 'Target'];
      final links = (spec?['links'] as List?)?.map((e) => '$e').toList() ?? const [];
      final targetRole = spec?['targetRole']?.toString() ?? '';
      return InteractiveFamilyTreeWidget(
        nodes: nodes,
        links: links,
        targetRole: targetRole,
      );
    }

    if (specType == 'direction_grid' || mechanic == GameMechanic.directionGrid) {
      final tx = (spec?['targetX'] as num?)?.toInt() ?? 4;
      final ty = (spec?['targetY'] as num?)?.toInt() ?? 3;
      return InteractiveDirectionGrid(targetX: tx, targetY: ty);
    }

    if (specType == 'coding' || mechanic == GameMechanic.codingKeyboard) {
      return InteractiveCodingKeyboard(
        sampleFrom: spec?['sampleFrom']?.toString() ?? topic.title,
        sampleTo: spec?['sampleTo']?.toString() ?? 'Pattern',
        target: spec?['target']?.toString() ?? 'Decode',
        answerWord: spec?['answerWord']?.toString() ?? '',
        onTypedChanged: onCipherTyped,
      );
    }

    if (specType == 'number_series' || mechanic == GameMechanic.numberSeries) {
      final blocks = (spec?['blocks'] as List?)?.map((e) => '$e').toList() ??
          const ['?', '→', 'Solve'];
      final diffs = (spec?['diffs'] as List?)?.map((e) => '$e').toList() ?? const [];
      return NumberSeriesBlocksWidget(
        blocks: blocks,
        diffs: diffs,
        showPatternHints: showHint || isSubmitted,
      );
    }

    if (specType == 'matrix' || mechanic == GameMechanic.matrixGrid) {
      final rawRows = spec?['rows'] as List?;
      final rows = rawRows
              ?.map((r) => (r as List).map((c) => '$c').toList())
              .toList() ??
          const [
            ['A', 'B', 'C'],
            ['D', 'E', '?'],
          ];
      return MatrixGridPuzzleWidget(rows: rows);
    }

    if (specType == 'mirror_water' || mechanic == GameMechanic.mirrorWater) {
      return InteractiveMirrorWaterStudio(
        mode: spec?['mode']?.toString() ??
            (topic.id.contains('water') ? 'water' : 'mirror'),
        label: spec?['label']?.toString() ?? 'E',
      );
    }

    if (specType == 'dice3d' || mechanic == GameMechanic.dice3d) {
      return InteractiveDice3DWidget(
        front: (spec?['front'] as num?)?.toInt() ?? 2,
        top: (spec?['top'] as num?)?.toInt() ?? 1,
        right: (spec?['right'] as num?)?.toInt() ?? 3,
      );
    }

    if (specType == 'paper_fold' || mechanic == GameMechanic.paperFold) {
      return InteractivePaperFoldWidget(
        folds: (spec?['folds'] as num?)?.toInt() ?? 2,
        pattern: spec?['pattern']?.toString() ?? 'center_cluster',
      );
    }

    if (specType == 'figure_studio' || mechanic == GameMechanic.figureStudio) {
      return NonVerbalFigureStudio(
        kind: spec?['kind']?.toString() ?? 'count_triangles_4',
      );
    }

    if (specType == 'drag_order' || mechanic == GameMechanic.dragDropOrder) {
      final items = (spec?['items'] as List?)?.map((e) => '$e').toList() ??
          const ['1st', '2nd', '3rd', '4th'];
      return InteractiveDragOrderWidget(
        title: 'Drag & Drop Order Scratchpad',
        items: items,
      );
    }

    return const SizedBox.shrink();
  }
}
