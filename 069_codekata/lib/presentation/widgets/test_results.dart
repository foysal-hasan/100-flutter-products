import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/runtime/runner.dart';
import '../dojo_context.dart';
import 'code_block.dart';

class TestResults extends StatelessWidget {
  const TestResults({
    super.key,
    required this.challenge,
    required this.report,
    required this.earned,
    required this.onSolution,
  });

  final Challenge challenge;
  final TestReport? report;

  /// Points earned by this run.
  final int earned;
  final VoidCallback onSolution;

  @override
  Widget build(BuildContext context) {
    final report = this.report;
    if (report == null) {
      return const EmptyState(
        icon: Icons.play_circle_outline_rounded,
        title: 'No test run yet',
        message:
            'Write your function and run the tests. They run on your phone.',
      );
    }
    final tone = report.isSolved ? context.pass : context.colors.error;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                report.isSolved
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: tone,
                size: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.error != null
                          ? 'The code did not start'
                          : report.isSolved
                          ? 'All ${report.cases.length} tests passed'
                          : '${report.passed} of ${report.cases.length} tests passed',
                      style: context.text.titleLarge,
                    ),
                    if (earned > 0)
                      Text(
                        '+$earned points',
                        style: context.text.titleSmall?.copyWith(color: tone),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (report.error != null) ...[
          const SizedBox(height: 14),
          ConsoleView(
            lines: const [],
            error: report.errorLine == null
                ? report.error
                : 'Line ${report.errorLine}\n${report.error}',
          ),
        ],
        const SizedBox(height: 6),
        for (final c in report.cases)
          _CaseCard(result: c, functionName: challenge.functionName),
        if (report.console.isNotEmpty) ...[
          const SectionHeader('Console'),
          ConsoleView(lines: report.console),
        ],
        if (report.isSolved) ...[
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: onSolution,
            child: const Text('Compare with the reference solution'),
          ),
        ],
      ],
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.result, required this.functionName});

  final CaseResult result;
  final String functionName;

  @override
  Widget build(BuildContext context) {
    final test = result.test;
    final tone = result.passed ? context.pass : context.colors.error;
    final mono = CodeTheme.style(13).copyWith(color: context.colors.onSurface);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              result.passed ? Icons.check_rounded : Icons.close_rounded,
              color: tone,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: test.isHidden
                  ? Text(
                      result.passed
                          ? 'Hidden test'
                          : 'Hidden test: think of edge cases',
                      style: context.text.bodyMedium,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(test.call(functionName), style: mono),
                        if (!result.passed) ...[
                          const SizedBox(height: 8),
                          Text('expected ${test.expectedText}', style: mono),
                          Text(
                            result.error ?? 'got      ${result.actual}',
                            style: mono.copyWith(color: tone),
                          ),
                          if (result.actual == 'undefined')
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'Did you forget to return the result?',
                                style: context.text.bodySmall,
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
