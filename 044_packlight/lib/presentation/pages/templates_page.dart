import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import 'template_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Templates')),
    body: CollectionView<PackTemplate>(
      empty: const EmptyState(
        icon: Icons.dashboard_customize_outlined,
        title: 'No templates',
        message: 'Save a good list from the menu of any trip.',
      ),
      builder: (context, templates) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisExtent: 220,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: templates.length,
        itemBuilder: (context, i) => _TemplateCard(templates[i]),
      ),
    ),
  );
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard(this.template);

  final PackTemplate template;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(TemplatePage(templateId: template.id)),
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          color: context.colors.primary.withValues(alpha: 0.12),
          child: Row(
            children: [
              Icon(
                tripIcon(template.type),
                size: 36,
                color: context.colors.primary,
              ),
              const Spacer(),
              Text(
                context.unit.large(template.grams),
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
        _CategoryStripe(template),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Expanded(
                  child: Text(
                    template.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  plural(template.items.length, 'item'),
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Weight share of each category as a thin coloured band.
class _CategoryStripe extends StatelessWidget {
  const _CategoryStripe(this.template);

  final PackTemplate template;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 6,
    child: Row(
      children: [
        for (final c in ItemCategory.values)
          if (template.items
                  .where((i) => i.category == c)
                  .fold(0, (sum, i) => sum + i.totalGrams)
              case final grams when grams > 0)
            Expanded(
              flex: grams,
              child: ColoredBox(color: c.color, child: const SizedBox.expand()),
            ),
      ],
    ),
  );
}
