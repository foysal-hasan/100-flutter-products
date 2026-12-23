import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../cubits/timer_cubit.dart';
import '../work_context.dart';

/// Describes work before starting the clock, or corrects [running].
Future<void> showTimerSheet(
  BuildContext context, {
  RunningTimer? running,
  String? projectId,
}) => context.sheet<void>(
  (_) => _TimerSheet(running: running, projectId: projectId),
);

class _TimerSheet extends StatefulWidget {
  const _TimerSheet({this.running, this.projectId});

  final RunningTimer? running;
  final String? projectId;

  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  late final _note = TextEditingController(text: widget.running?.note);
  late String? _projectId = widget.running?.projectId ?? widget.projectId;
  late String _task = widget.running?.task ?? '';
  late DateTime? _startedAt = widget.running?.startedAt;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final projectId = _projectId;
    if (projectId == null) return;
    final startedAt = _startedAt;
    final note = _note.text.trim();
    if (startedAt == null) {
      Navigator.of(context).pop();
      context.switchTimer(projectId: projectId, task: _task, note: note);
      return;
    }
    context.read<TimerCubit>().update(
      RunningTimer(
        projectId: projectId,
        startedAt: startedAt,
        task: _task,
        note: note,
      ),
    );
    Navigator.of(context).pop();
  }

  /// A start time later than now means yesterday.
  Future<void> _pickStart(DateTime current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    final now = DateTime.now();
    var start = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (start.isAfter(now)) start = start.subtract(const Duration(days: 1));
    setState(() => _startedAt = start);
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.all<Project>().where((p) => !p.archived).toList();
    final project = projects.where((p) => p.id == _projectId).firstOrNull;
    final startedAt = _startedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.running == null ? 'Start timer' : 'Edit timer',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('timer_note'),
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'What are you working on?',
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in projects)
              ChoiceChip(
                selected: p.id == _projectId,
                selectedColor: Color(p.color),
                label: Text(
                  p.name,
                  style: TextStyle(
                    color: p.id == _projectId
                        ? Colors.white
                        : context.colors.onSurface,
                  ),
                ),
                onSelected: (_) => setState(() {
                  _projectId = p.id;
                  if (!p.tasks.contains(_task)) _task = '';
                }),
              ),
          ],
        ),
        if (project != null && project.tasks.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('Task', style: context.text.labelLarge),
          const SizedBox(height: 8),
          ChoiceChips<String>(
            values: project.tasks,
            selected: _task,
            onSelected: (t) => setState(() => _task = _task == t ? '' : t),
          ),
        ],
        if (startedAt != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_rounded),
            title: Text('Started at ${Fmt.time(startedAt)}'),
            subtitle: Text(
              startedAt.isSameDay(DateTime.now()) ? 'Today' : 'Yesterday',
            ),
            trailing: const Icon(Icons.edit_outlined, size: 20),
            onTap: () => _pickStart(startedAt),
          ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: project == null ? null : _save,
          icon: Icon(
            widget.running == null
                ? Icons.play_arrow_rounded
                : Icons.check_rounded,
          ),
          label: Text(widget.running == null ? 'Start' : 'Save'),
        ),
      ],
    );
  }
}
