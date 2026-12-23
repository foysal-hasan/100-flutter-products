import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/quick_add.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import '../pages/task_form_page.dart';
import 'task_row.dart';

/// One-line capture with live recognition of dates, projects and labels.
class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final _controller = TextEditingController();
  late QuickAdd _parsed = _parse('');

  QuickAdd _parse(String text) => QuickAdd.parse(
    text,
    now: DateTime.now(),
    projects: context.read<CollectionCubit<Project>>().items,
    labels: context.read<CollectionCubit<Label>>().items,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Task _task() {
    final now = DateTime.now();
    final task = _parsed.toTask(id: newId(), now: now);
    final defaultsToToday = context.read<PlannerCubit>().state.newTasksToday;
    return task.due == null && defaultsToToday ? task.rescheduled(now) : task;
  }

  void _insert(String token) {
    final text = _controller.text;
    final spacer = text.isEmpty || text.endsWith(' ') ? '' : ' ';
    _controller.text = '$text$spacer$token';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    setState(() => _parsed = _parse(_controller.text));
  }

  void _save() {
    if (_parsed.title.isEmpty) return;
    final task = _task();
    context.read<CollectionCubit<Task>>().add(task);
    context
      ..pop<void>()
      ..toast('Added "${task.title}"');
  }

  void _openForm() {
    final task = _task();
    context
      ..pop<void>()
      ..push<void>(TaskFormPage(draft: task));
  }

  @override
  Widget build(BuildContext context) {
    final p = _parsed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (text) => setState(() => _parsed = _parse(text)),
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            hintText: 'Call Lena tomorrow 14:30 #website ~30m',
          ),
        ),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (p.due != null)
              Pill(
                [
                  Fmt.weekday(p.due!),
                  if (p.hasTime) Fmt.time(p.due!),
                ].join(' '),
                icon: Icons.event_rounded,
              ),
            if (p.recurrence != null)
              Pill(p.recurrence!.label, icon: Icons.repeat_rounded),
            if (p.project != null)
              Pill(
                p.project!.name,
                icon: Icons.folder_rounded,
                color: Color(p.project!.color),
              ),
            if (p.priority != TaskPriority.none)
              Pill(
                p.priority.label,
                icon: Icons.flag_rounded,
                color: p.priority.color,
              ),
            if (p.estimate > 0)
              Pill(formatMinutes(p.estimate), icon: Icons.timer_outlined),
            for (final label in p.labels)
              Pill('@${label.name}', color: Color(label.color)),
            if (p.title == _controller.text.trim())
              Text(
                'Type a date, #project, @label, !high or ~30m.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: Gap.sm,
            children: [
              for (final token in const [
                'today',
                'tomorrow',
                'next week',
                'every week',
                '!high',
                '~30m',
              ])
                ActionChip(label: Text(token), onPressed: () => _insert(token)),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _openForm,
                child: const Text('More fields'),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: FilledButton(
                onPressed: p.title.isEmpty ? null : _save,
                child: const Text('Add task'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Opens [QuickAddSheet]. Shared by the main tabs.
class QuickAddButton extends StatelessWidget {
  const QuickAddButton({super.key, required this.heroTag});

  final String heroTag;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: heroTag,
    onPressed: () => context.sheet<void>((_) => const QuickAddSheet()),
    icon: const Icon(Icons.add_rounded),
    label: const Text('Add task'),
  );
}
