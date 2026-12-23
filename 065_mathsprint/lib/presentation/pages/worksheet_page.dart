import 'dart:math';

import 'package:flutter/services.dart';
import 'package:mathsprint/core/core.dart';

import '../../domain/preset.dart';
import '../../domain/skill.dart';
import '../widgets/style.dart';

/// Problems to copy into a document and print, with an answer key.
class WorksheetPage extends StatefulWidget {
  const WorksheetPage({super.key});

  @override
  State<WorksheetPage> createState() => _WorksheetPageState();
}

class _WorksheetPageState extends State<WorksheetPage> {
  Skill _skill = Skill.multiplication;
  int _level = 2;
  int _count = 20;
  int _seed = 1;
  bool _showAnswers = false;

  List<Problem> get _problems {
    final factory = ProblemFactory(Random(_seed * 100 + _level));
    return [for (var i = 0; i < _count; i++) factory.next(_skill, _level)];
  }

  Future<void> _copy() async {
    final text = worksheetText('${_skill.label}, level $_level', _problems);
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('Copied. Paste it into any document to print.');
  }

  @override
  Widget build(BuildContext context) {
    final problems = _problems;
    final half = (problems.length / 2).ceil();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Worksheet'),
        actions: [
          IconButton(
            tooltip: 'New problems',
            onPressed: () => setState(() => _seed++),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: _showAnswers ? 'Hide answers' : 'Show answers',
            onPressed: () => setState(() => _showAnswers = !_showAnswers),
            icon: Icon(
              _showAnswers
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          DropdownButtonFormField<Skill>(
            initialValue: _skill,
            decoration: const InputDecoration(labelText: 'Skill'),
            items: [
              for (final skill in Skill.values)
                DropdownMenuItem(
                  value: skill,
                  child: Row(
                    spacing: 10,
                    children: [SkillBadge(skill, size: 26), Text(skill.label)],
                  ),
                ),
            ],
            onChanged: (s) => setState(() => _skill = s ?? _skill),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Level', style: context.text.titleMedium),
              QuantityStepper(
                value: _level,
                max: maxLevel,
                onChanged: (v) => setState(() => _level = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ChoiceChips<int>(
            values: const [10, 20, 30, 40],
            selected: _count,
            labelOf: (n) => '$n problems',
            onSelected: (n) => setState(() => _count = n),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFD5DAE3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_skill.label}, level $_level',
                  style: context.text.titleMedium?.copyWith(
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < half; i++)
                  Row(
                    children: [
                      for (final index in [i, i + half])
                        Expanded(
                          child: index < problems.length
                              ? _Line(
                                  number: index + 1,
                                  problem: problems[index],
                                  showAnswer: _showAnswers,
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton.icon(
          onPressed: _copy,
          icon: const Icon(Icons.copy_rounded, size: 20),
          label: const Text('Copy with answer key'),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.number,
    required this.problem,
    required this.showAnswer,
  });

  final int number;
  final Problem problem;
  final bool showAnswer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '$number.',
            style: context.text.bodySmall?.copyWith(
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              showAnswer
                  ? problem.solved
                  : problem.text.contains('?')
                  ? problem.text.replaceFirst('?', '___')
                  : '${problem.text} =',
              style: context.text.titleMedium?.copyWith(
                color: const Color(0xFF111827),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
