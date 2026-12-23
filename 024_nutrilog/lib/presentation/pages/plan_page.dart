import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/macro_style.dart';
import 'day_page.dart';
import 'shopping_page.dart';

/// The next seven days and what they need from the shop.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final diary = context.watchDiary();
    final list = watchShoppingList(context);
    final open = list.where((i) => !i.done).length;
    final planned = [
      for (var i = 1; i <= 7; i++)
        if (diary.on(addDays(today, i)).isNotEmpty) i,
    ].length;
    return Scaffold(
      appBar: AppBar(title: const Text('Plan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            color: context.colors.primary,
            onTap: () => context.push<void>(const ShoppingPage()),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_basket_rounded,
                  size: 32,
                  color: context.colors.onPrimary,
                ),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shopping list',
                        style: context.text.titleLarge?.copyWith(
                          color: context.colors.onPrimary,
                        ),
                      ),
                      Text(
                        open == 0
                            ? 'Everything is in the bag'
                            : '$open to buy for $planned planned days',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.colors.onPrimary,
                ),
              ],
            ),
          ),
          const SectionHeader('Next seven days'),
          for (var i = 1; i <= 7; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PlannedDay(day: addDays(today, i), diary: diary),
            ),
        ],
      ),
    );
  }
}

class _PlannedDay extends StatelessWidget {
  const _PlannedDay({required this.day, required this.diary});

  final DateTime day;
  final Diary diary;

  @override
  Widget build(BuildContext context) {
    final entries = diary.on(day);
    final total = diary.eatenOn(day);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(DayPage(day: day)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  Fmt.pattern('EEE', day),
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text('${day.day}', style: context.text.titleLarge),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: entries.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Nothing planned',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final e in entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '${e.meal.label}: ${e.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyLarge,
                          ),
                        ),
                      const SizedBox(height: Gap.sm),
                      MacroBar(total, height: 6),
                      const SizedBox(height: 6),
                      Text(
                        '${context.energy(total.calories)} of ${context.energy(diary.budgetOn(day))}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
          ),
          Icon(
            entries.isEmpty ? Icons.add_rounded : Icons.chevron_right_rounded,
          ),
        ],
      ),
    );
  }
}
