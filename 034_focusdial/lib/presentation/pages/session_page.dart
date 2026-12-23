import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../widgets/session_fields.dart';
import '../widgets/task_picker.dart';
import '../widgets/visuals.dart';

/// Edits a logged session, or adds one that was done away from the timer.
class SessionPage extends StatefulWidget {
  const SessionPage({super.key, this.session});

  final FocusSession? session;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  late FocusSession _session =
      widget.session ??
      FocusSession(
        id: newId(),
        startedAt: DateTime.now().subtract(const Duration(minutes: 25)),
        minutes: 25,
      );
  late final _note = TextEditingController(text: _session.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _set(FocusSession session) => setState(() => _session = session);

  DateTime get _end =>
      _session.startedAt.add(Duration(minutes: _session.minutes));

  Future<void> _pickTask() async {
    final picked = await pickTask(context);
    if (picked != null && mounted) {
      _set(_session.copyWith(taskId: () => picked.$1));
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final start = _session.startedAt;
    final picked = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    _set(
      _session.copyWith(
        startedAt: DateTime(
          picked.year,
          picked.month,
          picked.day,
          start.hour,
          start.minute,
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final start = _session.startedAt;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (picked == null || !mounted) return;
    _set(
      _session.copyWith(
        startedAt: DateTime(
          start.year,
          start.month,
          start.day,
          picked.hour,
          picked.minute,
        ),
      ),
    );
  }

  void _save() {
    final cubit = context.read<CollectionCubit<FocusSession>>();
    final session = _session.copyWith(note: _note.text.trim());
    widget.session == null ? cubit.add(session) : cubit.update(session);
    context.pop<void>();
  }

  void _delete() {
    final session = widget.session!;
    final cubit = context.read<CollectionCubit<FocusSession>>()
      ..remove(session.id);
    context
      ..undoToast('Session deleted', () => cubit.add(session))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<CollectionCubit<FocusTask>>().byId(
      _session.taskId ?? '',
    );
    // A minute of tolerance keeps the prefilled "just now" valid.
    final inFuture = _end.isAfter(
      DateTime.now().add(const Duration(minutes: 1)),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session == null ? 'Add session' : 'Session'),
        actions: [
          if (widget.session != null)
            IconButton(
              tooltip: 'Delete session',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(
          onPressed: inFuture ? null : _save,
          child: const Text('Save session'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  '${_session.minutes} min',
                  style: context.text.displaySmall,
                ),
              ),
              Text(
                '${Fmt.time(_session.startedAt)} to ${Fmt.time(_end)}',
                style: context.text.bodyLarge?.copyWith(color: context.muted),
              ),
            ],
          ),
          Slider(
            value: _session.minutes.clamp(1, 180).toDouble(),
            min: 1,
            max: 180,
            semanticFormatterCallback: (v) => '${v.round()} minutes',
            onChanged: (v) => _set(_session.copyWith(minutes: v.round())),
          ),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_rounded, size: 20),
                  label: FittedBox(
                    child: Text(Fmt.weekday(_session.startedAt)),
                  ),
                ),
              ),
              const SizedBox(width: Gap.sm),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: _pickTime,
                  child: Text(Fmt.time(_session.startedAt)),
                ),
              ),
            ],
          ),
          if (inFuture)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: Text(
                'A session cannot end in the future.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SizedBox(height: Gap.md),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: _pickTask,
            child: Row(
              children: [
                Icon(Icons.adjust_rounded, color: context.muted),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    task?.title ?? 'Not linked to a task',
                    style: context.text.titleSmall,
                  ),
                ),
                Icon(Icons.unfold_more_rounded, color: context.muted),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          SessionFields(
            rating: _session.rating,
            distractions: _session.distractions,
            note: _note,
            onRating: (r) => _set(_session.copyWith(rating: r)),
            onDistractions: (d) => _set(_session.copyWith(distractions: d)),
          ),
        ],
      ),
    );
  }
}
