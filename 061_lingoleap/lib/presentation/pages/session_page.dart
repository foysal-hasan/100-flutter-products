import 'package:lingoleap/core/core.dart';

import '../../domain/answer_check.dart';
import '../../domain/session.dart';
import '../cubits/learner_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/session_cubit.dart';
import '../cubits/study_recorder.dart';
import '../widgets/exercise_view.dart';
import '../widgets/mascot.dart';
import 'summary_page.dart';

class SessionPage extends StatelessWidget {
  const SessionPage({super.key, required this.plan});

  final SessionPlan plan;

  @override
  Widget build(BuildContext context) => BlocProvider<SessionCubit>(
    create: (context) => SessionCubit(
      plan,
      strictAccents: context.read<PrefsCubit>().state.strictAccents,
    ),
    child: _SessionView(plan: plan),
  );
}

class _SessionView extends StatelessWidget {
  const _SessionView({required this.plan});

  final SessionPlan plan;

  Future<void> _quit(BuildContext context) async {
    final leave = await context.confirm(
      title: 'Leave now?',
      message: 'Progress in this session will be lost.',
      action: 'Leave',
    );
    if (leave && context.mounted) context.pop<void>();
  }

  void _check(BuildContext context) {
    FocusScope.of(context).unfocus();
    final grade = context.read<SessionCubit>().check();
    if (!grade.isCorrect && plan.costsHearts) {
      context.read<LearnerCubit>().loseHeart();
    }
  }

  void _continue(BuildContext context) {
    final session = context.read<SessionCubit>();
    final hearts =
        context.read<LearnerCubit>().learner?.heartsAt(DateTime.now()) ?? 0;
    final outOfHearts =
        plan.costsHearts && hearts == 0 && session.state.grade == Grade.wrong;
    if (session.hasFailed || outOfHearts) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => SessionFailedPage(plan: plan)),
      );
      return;
    }
    session.next();
    if (!session.state.isFinished) return;
    final outcome = StudyRecorder.of(
      context,
    ).finish(plan, session.state, session.startedAt);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => SummaryPage(outcome: outcome)),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionCubit, SessionState>(
    buildWhen: (_, next) => !next.isFinished,
    builder: (context, state) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Leave session',
            onPressed: () => _quit(context),
            icon: const Icon(Icons.close_rounded),
          ),
          titleSpacing: 0,
          title: TweenAnimationBuilder<double>(
            tween: Tween(end: state.progress),
            duration: const Duration(milliseconds: 300),
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 14,
              borderRadius: BorderRadius.circular(14),
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
          actions: [_StatusPill(plan: plan, state: state)],
        ),
        body: ExerciseView(
          key: ValueKey(state.step),
          state: state,
          onSubmit: () => _check(context),
        ),
        bottomNavigationBar: _AnswerBar(
          state: state,
          onCheck: () => _check(context),
          onContinue: () => _continue(context),
        ),
      ),
    ),
  );
}

/// Hearts in lessons, remaining mistakes in checkpoints, nothing in practice.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.plan, required this.state});

  final SessionPlan plan;
  final SessionState state;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: switch (plan.kind) {
      SessionKind.lesson => Pill(
        '${context.watch<LearnerCubit>().learner?.heartsAt(DateTime.now()) ?? 0}',
        icon: Icons.favorite_rounded,
        color: context.colors.error,
      ),
      SessionKind.checkpoint => Pill(
        '${state.mistakes.length}/$checkpointMistakes',
        icon: Icons.close_rounded,
        color: context.colors.error,
      ),
      _ => const Pill('Practice', icon: Icons.favorite_border_rounded),
    },
  );
}

class _AnswerBar extends StatelessWidget {
  const _AnswerBar({
    required this.state,
    required this.onCheck,
    required this.onContinue,
  });

  final SessionState state;
  final VoidCallback onCheck;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final answer = state.queue.first.answer;
    final wrong = state.grade == Grade.wrong;
    final tone = wrong ? context.colors.error : context.colors.primary;
    final (title, detail) = switch (state.grade) {
      null => ('', ''),
      Grade.exact => ('Nicely done!', ''),
      Grade.accent => ('Correct, mind the accent', answer),
      Grade.typo => ('Almost, watch the spelling', answer),
      Grade.wrong => ('Correct answer', answer),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      color: tone.withValues(alpha: state.isChecked ? 0.13 : 0),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.isChecked) ...[
              Row(
                spacing: 12,
                children: [
                  Mascot(size: 48, mood: wrong ? Mood.sad : Mood.cheering),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (detail.isNotEmpty)
                          Text(detail, style: context.text.bodyLarge),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: tone,
                foregroundColor: wrong ? context.colors.onError : null,
              ),
              onPressed: state.isChecked
                  ? onContinue
                  : state.canCheck
                  ? onCheck
                  : null,
              child: Text(state.isChecked ? 'Continue' : 'Check'),
            ),
          ],
        ),
      ),
    );
  }
}
