import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/runtime/runner.dart';
import '../cubits/recorder.dart';
import '../dojo_context.dart';
import '../widgets/challenge_brief.dart';
import '../widgets/code_editor.dart';
import '../widgets/test_results.dart';
import 'solution_page.dart';

/// Read the task, write the function, run the tests.
class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key, required this.challengeId});

  final String challengeId;

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this);
  late final Challenge _challenge = context.readDojo().challenge(
    widget.challengeId,
  )!;
  late final Recorder _recorder = Recorder.of(context);
  late final _code = CodeController(
    text:
        context.readDojo().attempts[widget.challengeId]?.code ??
        _challenge.starter,
  );
  TestReport? _report;
  int _earned = 0;

  @override
  void dispose() {
    _tabs.dispose();
    _code.dispose();
    super.dispose();
  }

  void _run() {
    FocusScope.of(context).unfocus();
    final report = runTests(_code.text, _challenge);
    final earned = _recorder.recordRun(_challenge, _code.text, report);
    setState(() {
      _report = report;
      _earned = earned;
    });
    _tabs.animateTo(2);
  }

  Future<void> _reset() async {
    final ok = await context.confirm(
      title: 'Start over?',
      message: 'Your code is replaced by the starting code.',
      action: 'Start over',
    );
    if (!ok || !mounted) return;
    setState(() {
      _code.text = _challenge.starter;
      _report = null;
    });
    _recorder.saveDraft(_challenge, _challenge.starter);
  }

  Future<void> _openSolution() async {
    final solved = context.readDojo().isSolved(_challenge.id);
    if (!solved) {
      final ok = await context.confirm(
        title: 'Show the solution?',
        message: 'You can still solve it, but it will not earn points.',
        action: 'Show it',
      );
      if (!ok || !mounted) return;
      _recorder.revealSolution(_challenge);
    }
    await context.push<void>(SolutionPage(challengeId: _challenge.id));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (_, _) =>
        _recorder.saveDraft(_challenge, _code.text),
    child: Scaffold(
      appBar: AppBar(
        title: Text(_challenge.title),
        actions: [
          IconButton(
            tooltip: 'Start over',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          IconButton(
            tooltip: 'Solution',
            onPressed: _openSolution,
            icon: const Icon(Icons.key_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: context.pass,
          indicatorColor: context.pass,
          tabs: const [
            Tab(text: 'Task'),
            Tab(text: 'Code'),
            Tab(text: 'Tests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          ChallengeBrief(challenge: _challenge),
          CodeEditor(controller: _code, errorLine: _report?.errorLine),
          TestResults(
            challenge: _challenge,
            report: _report,
            earned: _earned,
            onSolution: _openSolution,
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _tabs,
        builder: (context, _) => SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Row(
            spacing: 12,
            children: [
              if (_tabs.index != 1)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _tabs.animateTo(1),
                    child: Text(_tabs.index == 0 ? 'Write code' : 'Edit code'),
                  ),
                ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _run,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Run tests'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
