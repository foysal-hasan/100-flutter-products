import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/event_template.dart';
import '../calendar_context.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/selected_day_cubit.dart';
import '../widgets/editor_widgets.dart';
import 'event_editor_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  void _use(BuildContext context, EventTemplate template) {
    final day = context.read<SelectedDayCubit>().state;
    final prefs = context.read<PrefsCubit>().state;
    context.push<void>(
      EventEditorPage(
        draft: template
            .startingAt(DateTime(day.year, day.month, day.day, 14))
            .copyWith(reminders: [?prefs.defaultReminder]),
      ),
    );
  }

  void _remove(BuildContext context, EventTemplate template) {
    final cubit = context.read<CollectionCubit<EventTemplate>>()
      ..remove(template.id);
    context.undoable('${template.title} removed', () => cubit.add(template));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Templates')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'template_add',
      onPressed: () => context.sheet<void>((_) => const _TemplateForm()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Template'),
    ),
    body: CollectionView<EventTemplate>(
      empty: const EmptyState(
        icon: Icons.copy_all_rounded,
        title: 'No templates yet',
        message: 'Save an event as a template to reuse it in two taps.',
      ),
      builder: (context, templates) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final t = templates[i];
          final color = context.calendarColor(t.calendarId);
          return AppCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
            onTap: () => _use(context, t),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.bolt_rounded, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.title, style: context.text.titleMedium),
                      Text(
                        [
                          minutesLabel(t.minutes),
                          if (t.location.isNotEmpty) t.location,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Options for ${t.title}',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => context.sheet<void>(
                        (_) => _TemplateForm(template: t),
                      ),
                      child: const Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: () => _remove(context, t),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _TemplateForm extends StatefulWidget {
  const _TemplateForm({this.template});

  final EventTemplate? template;

  @override
  State<_TemplateForm> createState() => _TemplateFormState();
}

class _TemplateFormState extends State<_TemplateForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.template?.title);
  late final _location = TextEditingController(text: widget.template?.location);
  late int _minutes = widget.template?.minutes ?? 60;
  late String _calendarId =
      widget.template?.calendarId ??
      context.read<CollectionCubit<EventCalendar>>().items.firstOrNull?.id ??
      '';

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final existing = widget.template;
    final template = EventTemplate(
      id: existing?.id ?? newId(),
      title: _title.text.trim(),
      calendarId: _calendarId,
      minutes: _minutes,
      location: _location.text.trim(),
      notes: existing?.notes ?? '',
    );
    final cubit = context.read<CollectionCubit<EventTemplate>>();
    existing == null ? cubit.add(template) : cubit.update(template);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.template == null ? 'New template' : 'Edit template',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _title,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        CalendarPicker(
          selected: _calendarId,
          onSelected: (id) => setState(() => _calendarId = id),
        ),
        ChoiceChips<int>(
          values: {15, 30, 45, 60, 90, 120, _minutes}.toList()..sort(),
          selected: _minutes,
          labelOf: minutesLabel,
          onSelected: (m) => setState(() => _minutes = m),
        ),
        TextFormField(
          controller: _location,
          decoration: const InputDecoration(labelText: 'Location'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save template')),
      ],
    ),
  );
}
