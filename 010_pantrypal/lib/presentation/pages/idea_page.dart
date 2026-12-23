import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/idea.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/product_art.dart';

/// An idea with the matching stock. Cooking it uses one of each ticked item.
class IdeaPage extends StatefulWidget {
  const IdeaPage({super.key, required this.idea});

  final Idea idea;

  @override
  State<IdeaPage> createState() => _IdeaPageState();
}

class _IdeaPageState extends State<IdeaPage> {
  Set<String>? _picked;

  Future<void> _cook(List<PantryItem> used) async {
    final items = context.read<CollectionCubit<PantryItem>>();
    final events = context.read<CollectionCubit<PantryEvent>>();
    final log = [for (final i in used) context.eventFor(i, EventKind.used, 1)];
    context
      ..undoBar('${widget.idea.title} cooked, enjoy', () async {
        for (final item in used) {
          await items.update(item);
        }
        for (final event in log) {
          await events.remove(event.id);
        }
      })
      ..pop<void>();
    for (final (i, item) in used.indexed) {
      if (await items.update(item.use(1))) await events.add(log[i]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final idea = widget.idea;
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    final now = Clock.now();
    final available =
        matchIdeas(
          [idea],
          context.watch<CollectionCubit<PantryItem>>().items,
          now,
          soon,
        ).firstOrNull?.available ??
        const <PantryItem>[];
    // Start with what needs using up.
    final picked = _picked ??= {
      for (final i in available)
        if (i.freshness(now, soon) == Freshness.soon) i.id,
    };
    final used = available.where((i) => picked.contains(i.id)).toList();
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: used.isEmpty ? null : () => _cook(used),
          child: Text(
            used.isEmpty
                ? 'Tick what you used'
                : 'Cooked, use ${countLabel(used.length, 'item')}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          Container(
            height: 200,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.tertiary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
            ),
            child: ProductArt(idea.art, size: 150),
          ),
          const SizedBox(height: Gap.lg),
          Text(idea.title, style: context.text.headlineMedium),
          Text(
            '${idea.minutes} minutes. Also needs '
            '${idea.alsoNeeds.toLowerCase()}.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('You have'),
          if (available.isEmpty) const Text('Nothing that fits right now.'),
          for (final i in available)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              secondary: ProductTile(
                i.art,
                size: 44,
                color: freshnessColor(i.freshness(now, soon)),
              ),
              title: Text(i.name),
              subtitle: Text(expiryLabel(i.nextExpiry!)),
              value: picked.contains(i.id),
              onChanged: (on) =>
                  setState(() => on! ? picked.add(i.id) : picked.remove(i.id)),
            ),
          const SectionHeader('How'),
          for (final (i, step) in idea.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.lg,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: context.colors.primary,
                    child: Text(
                      '${i + 1}',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(step, style: context.text.bodyLarge),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
