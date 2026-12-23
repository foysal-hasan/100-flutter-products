import 'package:meetly/core/core.dart';

import '../../domain/agenda_template.dart';
import '../meeting_context.dart';
import 'meeting_editor_page.dart';
import 'template_form_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  void _remove(BuildContext context, AgendaTemplate template) {
    final cubit = context.read<CollectionCubit<AgendaTemplate>>()
      ..remove(template.id);
    context.undoable('${template.name} removed', () => cubit.add(template));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Agenda templates')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_template',
      onPressed: () => context.push<void>(const TemplateFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Template'),
    ),
    body: CollectionView<AgendaTemplate>(
      empty: const EmptyState(
        icon: Icons.dashboard_customize_outlined,
        title: 'No templates yet',
        message: 'Save the agenda of a good meeting and use it again.',
      ),
      builder: (context, templates) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final t = templates[i];
          return AppCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 6, 16),
            onTap: () => context.push<void>(TemplateFormPage(template: t)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(t.name, style: context.text.titleMedium),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.push<void>(MeetingEditorPage(template: t)),
                      child: const Text('Use'),
                    ),
                    IconButton(
                      tooltip: 'Remove ${t.name}',
                      onPressed: () => _remove(context, t),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    ),
                  ],
                ),
                for (final (text, minutes) in t.topics)
                  Padding(
                    padding: const EdgeInsets.only(right: 12, bottom: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(text)),
                        Text(
                          '$minutes min',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  '${minutesLabel(t.minutes)} in total',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
