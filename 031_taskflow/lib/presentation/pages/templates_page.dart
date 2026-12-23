import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/task_actions.dart';
import '../widgets/task_row.dart';
import 'project_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Templates')),
    body: CollectionView<ProjectTemplate>(
      empty: const EmptyState(
        icon: Icons.copy_all_rounded,
        title: 'No templates',
        message: 'Open a project and choose "Save as template".',
      ),
      builder: (context, templates) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) {
          final template = templates[i];
          final color = Color(template.color);
          return AppCard(
            onTap: () =>
                context.push<void>(TemplatePage(templateId: template.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.copy_all_rounded, color: color),
                    const SizedBox(width: Gap.sm),
                    Expanded(
                      child: Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                  ],
                ),
                if (template.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    template.description,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: Gap.md),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill('${template.items.length} tasks', color: color),
                    Pill('${template.lengthInDays + 1} days', color: color),
                    for (final section in template.sections)
                      Pill(section, color: context.colors.onSurfaceVariant),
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

/// Preview of a template with the dates it would produce.
class TemplatePage extends StatefulWidget {
  const TemplatePage({super.key, required this.templateId});

  final String templateId;

  @override
  State<TemplatePage> createState() => _TemplatePageState();
}

class _TemplatePageState extends State<TemplatePage> {
  DateTime _start = DateTime.now().dateOnly;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: now.dateOnly,
      lastDate: DateTime(now.year + 2, now.month, now.day),
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  Future<void> _create(ProjectTemplate template) async {
    final projects = context.read<CollectionCubit<Project>>();
    final tasks = context.read<CollectionCubit<Task>>();
    final name = _name.text.trim();
    final plan = instantiateTemplate(
      template,
      name: name.isEmpty ? template.name : name,
      start: _start,
      now: DateTime.now(),
      newId: newId,
    );
    if (!await projects.add(plan.project)) return;
    for (final task in plan.tasks.reversed) {
      await tasks.add(task);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => ProjectPage(projectId: plan.project.id),
      ),
    );
  }

  void _delete(ProjectTemplate template) {
    final cubit = context.read<CollectionCubit<ProjectTemplate>>()
      ..remove(template.id);
    context
      ..undoToast('Template deleted', () => cubit.add(template))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final template = context.watch<CollectionCubit<ProjectTemplate>>().byId(
      widget.templateId,
    );
    if (template == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: Text(template.name),
        actions: [
          IconButton(
            tooltip: 'Delete template',
            onPressed: () => _delete(template),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(
          onPressed: () => _create(template),
          child: Text('Create project with ${template.items.length} tasks'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: 'Project name',
              hintText: template.name,
            ),
          ),
          const SizedBox(height: Gap.sm),
          OutlinedButton.icon(
            onPressed: _pickStart,
            icon: const Icon(Icons.event_rounded),
            label: Text('Starts ${Fmt.weekday(_start)}'),
          ),
          for (final section in <String?>[
            if (template.items.any((i) => i.section == null)) null,
            ...template.sections,
          ]) ...[
            SectionHeader(section ?? 'General'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final item in template.items.where(
                    (i) => i.section == section,
                  ))
                    _ItemRow(item: item, start: _start),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.start});

  final TemplateItem item;
  final DateTime start;

  @override
  Widget build(BuildContext context) {
    final offset = item.dayOffset;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.flag_rounded, size: 16, color: item.priority.color),
          const SizedBox(width: 10),
          Expanded(child: Text(item.title, style: context.text.bodyLarge)),
          const SizedBox(width: Gap.sm),
          Text(
            [
              if (offset != null)
                Fmt.dayMonth(
                  DateTime(start.year, start.month, start.day + offset),
                ),
              if (item.estimate > 0) formatMinutes(item.estimate),
            ].join('\n'),
            textAlign: TextAlign.right,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
