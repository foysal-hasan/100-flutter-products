import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/idea.dart';
import '../../domain/idea_book.dart';
import '../../domain/pantry_item.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/product_art.dart';
import 'idea_page.dart';

class IdeasPage extends StatefulWidget {
  const IdeasPage({super.key});

  @override
  State<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends State<IdeasPage> {
  bool _quick = false;

  @override
  Widget build(BuildContext context) {
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    return Scaffold(
      appBar: AppBar(title: const Text('Use-it-up ideas')),
      body: CollectionView<PantryItem>(
        builder: (context, items) {
          final matches = matchIdeas(
            ideaBook.where((i) => !_quick || i.minutes <= 15),
            items,
            Clock.now(),
            soon,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Text(
                'Loose recipes, not rules. Swap whatever you like.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ready in 15 minutes'),
                value: _quick,
                onChanged: (v) => setState(() => _quick = v),
              ),
              if (matches.isEmpty)
                const EmptyState(
                  icon: Icons.restaurant_outlined,
                  title: 'Nothing fits right now',
                  message: 'Add some food and ideas will follow.',
                ),
              for (final m in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: _MatchCard(m),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard(this.match);

  final IdeaMatch match;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(IdeaPage(idea: match.idea)),
    child: Row(
      spacing: Gap.lg,
      children: [
        ProductTile(match.idea.art, size: 84),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(match.idea.title, style: context.text.titleMedium),
              Text(
                match.available.map((i) => i.name.toLowerCase()).join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill('${match.idea.minutes} min'),
                  if (match.urgent > 0)
                    Pill(
                      'saves ${match.urgent}',
                      color: const Color(0xFFC47A12),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
