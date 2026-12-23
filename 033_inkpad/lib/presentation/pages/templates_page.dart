import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../widgets/markup_view.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_visuals.dart';
import 'editor_page.dart';
import 'template_form_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  void _use(BuildContext context, NoteTemplate template) {
    final note = template.createNote(id: newId(), now: DateTime.now());
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => EditorPage(note: note, isNew: true)),
    );
  }

  void _delete(BuildContext context, NoteTemplate template) {
    final cubit = context.read<CollectionCubit<NoteTemplate>>()
      ..remove(template.id);
    context.undoToast('Template deleted', () => cubit.add(template));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Start from a template')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_template',
      onPressed: () => context.push<void>(const TemplateFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New template'),
    ),
    body: CollectionView<NoteTemplate>(
      empty: const EmptyState(
        icon: Icons.dashboard_customize_outlined,
        title: 'No templates',
        message: 'Create one, or save any note as a template from its menu.',
      ),
      builder: (context, templates) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) {
          final template = templates[i];
          return AppCard(
            color: template.color.tone(context),
            padding: const EdgeInsets.fromLTRB(16, 6, 4, 14),
            onTap: () => _use(context, template),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit ${template.name}',
                      onPressed: () => context.push<void>(
                        TemplateFormPage(template: template),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Delete ${template.name}',
                      onPressed: () => _delete(context, template),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: MarkupView(template.body, maxBlocks: 4),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
