import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../built_in_templates.dart';
import '../map_context.dart';
import 'template_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  void _remove(BuildContext context, MapTemplate template) {
    final cubit = context.read<CollectionCubit<MapTemplate>>()
      ..remove(template.id);
    context.undoable('${template.title} removed', () => cubit.add(template));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Templates')),
    body: CollectionView<MapTemplate>(
      builder: (context, own) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const SectionHeader(
            'Yours',
            padding: EdgeInsets.only(top: 8, bottom: 12),
          ),
          if (own.isEmpty)
            const AppCard(
              child: Text('Save any map as a template from its details page.'),
            ),
          for (final (i, template) in own.indexed)
            _TemplateTile(
              template: template,
              icon: Icons.bookmark_rounded,
              color: Color(nodePalette[i % nodePalette.length]),
              onRemove: () => _remove(context, template),
            ),
          const SectionHeader('Ready to use'),
          for (final (i, (icon, template)) in builtInTemplates.indexed)
            _TemplateTile(
              template: template,
              icon: icon,
              color: Color(nodePalette[i % nodePalette.length]),
            ),
        ],
      ),
    ),
  );
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.icon,
    required this.color,
    this.onRemove,
  });

  final MapTemplate template;
  final IconData icon;
  final Color color;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
      onTap: () => context.push<void>(TemplatePage(template: template)),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(template.title, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  countLabel(template.outline.split('\n').length, 'idea'),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onRemove == null)
            const Icon(Icons.chevron_right_rounded)
          else
            IconButton(
              tooltip: 'Remove ${template.title}',
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
    ),
  );
}
