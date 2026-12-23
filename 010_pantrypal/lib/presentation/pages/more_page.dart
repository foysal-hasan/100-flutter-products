import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/storage_spot.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/product_settings.dart';
import 'history_page.dart';
import 'ideas_page.dart';
import 'inbox_page.dart';
import 'spots_page.dart';
import 'stocktake_page.dart';

/// Household overview and everything that does not need its own tab.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final events = context.watch<CollectionCubit<PantryEvent>>().items;
    final spots = context.watch<CollectionCubit<StorageSpot>>().items.length;
    final month = events.where(
      (e) => e.at.year == now.year && e.at.month == now.month,
    );
    final people = {for (final e in events) e.by};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Household'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PantrySettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.lg,
              children: [
                Text(
                  'Who did what in ${Fmt.pattern('MMMM', now)}',
                  style: context.text.titleMedium,
                ),
                for (final person in people)
                  _PersonRow(
                    name: person,
                    events: month.where((e) => e.by == person).toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.restaurant_rounded,
                title: 'Use-it-up ideas',
                subtitle: 'Meals from what is about to expire',
                onTap: () => context.push<void>(const IdeasPage()),
              ),
              OptionRow(
                icon: Icons.fact_check_outlined,
                title: 'Quick count',
                subtitle: 'Compare the app with the shelf',
                onTap: () => context.push<void>(const StocktakePage()),
              ),
              OptionRow(
                icon: Icons.edit_location_alt_outlined,
                title: 'Storage places',
                subtitle: countLabel(spots, 'place'),
                onTap: () => context.push<void>(const SpotsPage()),
              ),
              OptionRow(
                icon: Icons.history_rounded,
                title: 'History',
                subtitle: countLabel(events.length, 'change'),
                onTap: () => context.push<void>(const HistoryPage()),
              ),
              OptionRow(
                icon: Icons.notifications_none_rounded,
                title: 'Inbox',
                subtitle: 'Expiry dates and low stock',
                onTap: () => context.push<void>(const InboxPage()),
              ),
              OptionRow(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Budget, currency and expiry warning',
                onTap: () => context.push<void>(const PantrySettings()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.name, required this.events});

  final String name;
  final List<PantryEvent> events;

  @override
  Widget build(BuildContext context) {
    int count(EventKind kind) => events.where((e) => e.kind == kind).length;
    return Row(
      spacing: Gap.md,
      children: [
        Avatar(name, size: 42),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.titleSmall),
              Text(
                events.isEmpty
                    ? 'Nothing yet'
                    : '${count(EventKind.bought)} bought, '
                          '${count(EventKind.used)} used, '
                          '${count(EventKind.wasted)} thrown away',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
