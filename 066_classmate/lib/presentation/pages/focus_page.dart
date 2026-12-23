import 'package:classmate/core/core.dart';

import '../../domain/study.dart';
import '../cubits/focus_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../planner_context.dart';

/// Study timer. Time spent is logged to the course when it ends or is saved.
class FocusPage extends StatelessWidget {
  const FocusPage({super.key, this.courseId, this.title, this.planned});

  final String? courseId;
  final String? title;

  /// Planned session completed by this timer.
  final StudySession? planned;

  @override
  Widget build(BuildContext context) => BlocProvider<FocusCubit>(
    create: (context) => FocusCubit(
      planned?.minutes ??
          context.read<PlannerSettingsCubit>().state.focusMinutes,
    ),
    child: _FocusView(courseId: courseId, title: title, planned: planned),
  );
}

class _FocusView extends StatefulWidget {
  const _FocusView({this.courseId, this.title, this.planned});

  final String? courseId;
  final String? title;
  final StudySession? planned;

  @override
  State<_FocusView> createState() => _FocusViewState();
}

class _FocusViewState extends State<_FocusView> {
  late String? _courseId = widget.courseId;
  bool _saved = false;

  void _log(FocusState state) {
    if (_saved || _courseId == null) return;
    final minutes = state.elapsed.inMinutes;
    if (minutes < 1) {
      context.toast('Sessions under a minute are not saved');
      return;
    }
    _saved = true;
    final cubit = context.read<CollectionCubit<StudySession>>();
    final session = StudySession(
      id: widget.planned?.id ?? newId(),
      courseId: _courseId!,
      title: widget.planned?.title ?? widget.title ?? 'Focus session',
      start: DateTime.now().subtract(state.elapsed),
      minutes: minutes,
      examId: widget.planned?.examId,
      isDone: true,
    );
    widget.planned == null ? cubit.add(session) : cubit.update(session);
    context
      ..pop<void>()
      ..toast('${durationLabel(minutes)} logged');
  }

  Future<bool> _confirmLeave(FocusState state) async =>
      state.stage == FocusStage.ready ||
      _saved ||
      state.elapsed.inMinutes < 1 ||
      await context.confirm(
        title: 'Leave without saving?',
        message: '${durationLabel(state.elapsed.inMinutes)} would be lost.',
        action: 'Leave',
      );

  @override
  Widget build(BuildContext context) {
    final courses = context.watchPlanner().courses;
    _courseId ??= courses.firstOrNull?.id;
    final course = courses.where((c) => c.id == _courseId).firstOrNull;
    final tone = Color(course?.color ?? context.colors.primary.toARGB32());
    return BlocBuilder<FocusCubit, FocusState>(
      builder: (context, state) {
        final cubit = context.read<FocusCubit>();
        final running = state.stage == FocusStage.running;
        final ready = state.stage == FocusStage.ready;
        final finished = state.stage == FocusStage.finished;
        return PopScope(
          canPop: ready || _saved,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (await _confirmLeave(state) && context.mounted) {
              setState(() => _saved = true);
              await Future<void>.delayed(Duration.zero);
              if (context.mounted) context.pop<void>();
            }
          },
          child: Scaffold(
            appBar: AppBar(title: const Text('Focus')),
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            widget.planned?.title ??
                                widget.title ??
                                (ready
                                    ? 'What are you studying?'
                                    : 'Focus session'),
                            textAlign: TextAlign.center,
                            style: context.text.titleLarge,
                          ),
                          const SizedBox(height: 28),
                          ProgressRing(
                            value: state.progress,
                            size: 240,
                            thickness: 18,
                            color: tone,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Fmt.clock(
                                    finished ? state.elapsed : state.remaining,
                                  ),
                                  style: context.text.displayMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(switch (state.stage) {
                                  FocusStage.ready => 'ready',
                                  FocusStage.running => 'stay with it',
                                  FocusStage.paused => 'paused',
                                  FocusStage.finished => 'well done',
                                }, style: context.text.bodyMedium),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          if (ready && widget.planned == null)
                            ChoiceChips<int>(
                              values: const [15, 25, 45, 60, 90],
                              selected: state.total.inMinutes,
                              labelOf: (m) => '$m min',
                              onSelected: cubit.setMinutes,
                            ),
                          const SizedBox(height: 12),
                          if (ready && widget.courseId == null)
                            ChoiceChips<String>(
                              values: [for (final c in courses) c.id],
                              selected: _courseId ?? '',
                              labelOf: (id) =>
                                  courses.firstWhere((c) => c.id == id).code,
                              onSelected: (id) =>
                                  setState(() => _courseId = id),
                            )
                          else if (course != null)
                            Pill(
                              course.name,
                              color: tone,
                              icon: Icons.menu_book_rounded,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (state.stage == FocusStage.paused || running)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _log(state),
                            child: const Text('Finish early'),
                          ),
                        ),
                      Expanded(
                        child: FilledButton(
                          onPressed: course == null
                              ? null
                              : finished
                              ? () => _log(state)
                              : running
                              ? cubit.pause
                              : cubit.start,
                          child: Text(
                            finished
                                ? 'Save session'
                                : running
                                ? 'Pause'
                                : ready
                                ? 'Start'
                                : 'Resume',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
