import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import 'session_fields.dart';
import 'visuals.dart';

/// Shown when a focus round ends.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.session});

  final FocusSession session;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _note = TextEditingController();
  int _rating = 0;
  bool _taskDone = false;
  late List<DistractionReason> _distractions = widget.session.distractions;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save(FocusTask? task) {
    context.read<CollectionCubit<FocusSession>>().update(
      widget.session.copyWith(
        rating: _rating,
        note: _note.text.trim(),
        distractions: _distractions,
      ),
    );
    if (_taskDone && task != null) {
      context.read<CollectionCubit<FocusTask>>().update(
        task.copyWith(done: true),
      );
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final task = context.watch<CollectionCubit<FocusTask>>().byId(
      session.taskId ?? '',
    );
    final spent = context
        .watch<CollectionCubit<FocusSession>>()
        .state
        .items
        .where((s) => s.taskId == session.taskId && s.completed)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${session.minutes} ${session.minutes == 1 ? 'minute' : 'minutes'} logged',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          task == null
              ? 'Not linked to a task'
              : '${task.title}, $spent of ${task.estimate} sessions',
          style: context.text.bodyMedium?.copyWith(color: context.muted),
        ),
        const SizedBox(height: 20),
        SessionFields(
          rating: _rating,
          distractions: _distractions,
          note: _note,
          onRating: (r) => setState(() => _rating = r),
          onDistractions: (d) => setState(() => _distractions = d),
        ),
        if (task != null && !task.done)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('This task is finished'),
            value: _taskDone,
            onChanged: (v) => setState(() => _taskDone = v),
          ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Not now'),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: FilledButton(
                onPressed: () => _save(task),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
