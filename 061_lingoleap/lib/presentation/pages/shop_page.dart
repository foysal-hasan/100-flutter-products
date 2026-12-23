import 'package:lingoleap/core/core.dart';

import '../../domain/learner.dart';
import '../../domain/planner.dart';
import '../cubits/learner_cubit.dart';
import '../start_session.dart';
import '../study_context.dart';
import '../widgets/palette.dart';

/// Hearts and items paid with gems earned by studying.
class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final learner = context.watchLearner;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          if (learner != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Pill(
                '${learner.gems}',
                icon: Icons.diamond_rounded,
                color: gemColor,
              ),
            ),
        ],
      ),
      body: learner == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _HeartsCard(learner: learner),
                const SectionHeader('Items'),
                for (final item in ShopItem.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ItemCard(item: item, learner: learner),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Gems come from lessons, daily quests and medals. They '
                  'cannot be bought with money.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeartsCard extends StatelessWidget {
  const _HeartsCard({required this.learner});

  final Learner learner;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hearts = learner.heartsAt(now);
    final next = learner.nextHeartIn(now);
    return AppCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              for (var i = 0; i < maxHearts; i++)
                Icon(
                  i < hearts
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  size: 36,
                  color: i < hearts
                      ? context.colors.error
                      : context.colors.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            next == null
                ? 'Your hearts are full'
                : 'Next heart in ${next.inMinutes + 1} min',
            style: context.text.titleMedium,
          ),
          Text(
            'A wrong answer in a lesson costs one heart.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.startPractice(PracticeFocus.weak),
                child: const Text('Practise to earn a heart'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.learner});

  final ShopItem item;
  final Learner learner;

  (IconData, Color) _style(BuildContext context) => switch (item) {
    ShopItem.hearts => (Icons.favorite_rounded, context.colors.error),
    ShopItem.freeze => (Icons.ac_unit_rounded, gemColor),
    ShopItem.boost => (Icons.bolt_rounded, context.colors.tertiary),
  };

  Future<void> _buy(BuildContext context) async {
    await context.read<LearnerCubit>().buy(item);
    if (context.mounted) context.toast('${item.title} added');
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style(context);
    final blocked = learner.blockReason(item, DateTime.now());
    return AppCard(
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: context.text.titleMedium),
                Text(
                  blocked ?? item.description,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: gemColor,
              foregroundColor: const Color(0xFF06213D),
            ),
            onPressed: blocked == null ? () => _buy(context) : null,
            icon: const Icon(Icons.diamond_rounded, size: 16),
            label: Text('${item.price}'),
          ),
        ],
      ),
    );
  }
}
