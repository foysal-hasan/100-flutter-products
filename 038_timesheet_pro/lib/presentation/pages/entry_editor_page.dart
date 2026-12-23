import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/entry_time_card.dart';
import '../work_context.dart';
import 'project_page.dart';

/// Adds an entry for [day], or edits [entry]. Locked entries are read-only.
class EntryEditorPage extends StatefulWidget {
  const EntryEditorPage({super.key, this.entry, this.day, this.projectId});

  final TimeEntry? entry;
  final DateTime? day;
  final String? projectId;

  @override
  State<EntryEditorPage> createState() => _EntryEditorPageState();
}

class _EntryEditorPageState extends State<EntryEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _note = TextEditingController(text: widget.entry?.note);
  late String? _projectId = context
      .read<CollectionCubit<Project>>()
      .byId(widget.entry?.projectId ?? widget.projectId ?? '')
      ?.id;
  late String _task = widget.entry?.task ?? '';
  late bool _billable = widget.entry?.billable ?? true;
  late DateTime _start = widget.entry?.start ?? _suggestedStart();
  late Duration _duration = widget.entry?.duration ?? const Duration(hours: 1);

  DateTime _suggestedStart() => nextFreeStart(
    widget.day ?? DateTime.now(),
    context.read<CollectionCubit<TimeEntry>>().items,
    workStart: context.read<PrefsCubit>().state.workStart,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  TimeEntry _draft() => TimeEntry(
    id: widget.entry?.id ?? '',
    projectId: _projectId ?? '',
    start: _start,
    duration: _duration,
    task: _task,
    note: _note.text.trim(),
    billable: _billable,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<TimeEntry>>();
    final draft = _draft();
    widget.entry == null
        ? cubit.add(draft.copyWith(id: newId()))
        : cubit.update(draft);
    context.pop();
  }

  void _delete(TimeEntry entry) {
    final cubit = context.read<CollectionCubit<TimeEntry>>()..remove(entry.id);
    context
      ..undoable('Entry deleted', () => cubit.add(entry))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final submissions = context.all<WeekSubmission>();
    final locked = entry == null ? null : lockReason(entry, submissions);
    final weekLocked = isSubmitted(_start, submissions);
    final projects = context
        .all<Project>()
        .where((p) => !p.archived || p.id == entry?.projectId)
        .toList();
    final project = projects.where((p) => p.id == _projectId).firstOrNull;
    final overlaps = context.all<TimeEntry>().where(_draft().overlaps).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          locked != null
              ? 'Time entry'
              : entry == null
              ? 'Add time'
              : 'Edit time',
        ),
        actions: [
          if (entry != null && locked == null)
            IconButton(
              tooltip: 'Delete entry',
              onPressed: () => _delete(entry),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: locked != null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: weekLocked ? null : _save,
                child: const Text('Save entry'),
              ),
            ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (locked != null || weekLocked)
              _Banner(
                icon: Icons.lock_outline_rounded,
                text: locked == 'This time is on an invoice'
                    ? '$locked. Void the invoice to change it.'
                    : 'This week is submitted. Reopen it in the timesheet to '
                          'make changes.',
              ),
            AbsorbPointer(
              absorbing: locked != null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _projectId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Project'),
                    validator: (v) => v == null ? 'Choose a project' : null,
                    items: [
                      for (final p in projects)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ],
                    onChanged: (v) => setState(() {
                      _projectId = v;
                      _task = '';
                    }),
                  ),
                  if (project != null && project.tasks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ChoiceChips<String>(
                      values: project.tasks,
                      selected: _task,
                      onSelected: (t) =>
                          setState(() => _task = _task == t ? '' : t),
                    ),
                  ],
                  const SizedBox(height: 16),
                  EntryTimeCard(
                    start: _start,
                    duration: _duration,
                    onStart: (v) => setState(() => _start = v),
                    onDuration: (v) => setState(() => _duration = v),
                  ),
                  if (overlaps.isNotEmpty && locked == null)
                    _Banner(
                      icon: Icons.warning_amber_rounded,
                      text:
                          'Overlaps ${overlaps.map((e) => '${e.note.isEmpty ? 'an entry' : e.note} at ${Fmt.time(e.start)}').join(', ')}',
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('note'),
                    controller: _note,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'What did you do?',
                    ),
                  ),
                  if (project?.isBillable ?? false)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Billable'),
                      subtitle: Text(
                        _billable
                            ? 'Worth ${context.money(context.earned([_draft()]))}'
                            : 'Tracked, never invoiced',
                      ),
                      value: _billable,
                      onChanged: (v) => setState(() => _billable = v),
                    ),
                ],
              ),
            ),
            if (project != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.work_rounded, color: Color(project.color)),
                title: Text('Open ${project.name}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push<void>(ProjectPage(projectId: project.id)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      spacing: 10,
      children: [
        Icon(icon, size: 20),
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}
