import 'package:tablevine/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/guest.dart';
import '../../domain/table_alert.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/dining_settings.dart';
import '../widgets/option_row.dart';
import 'alerts_page.dart';
import 'diary_page.dart';
import 'guest_form_page.dart';
import 'guests_page.dart';
import 'inbox_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final needs = context.select((PreferencesCubit c) => c.state.needs);
    final visits = context.watch<CollectionCubit<Visit>>().items;
    final stats = DiningStats.from(
      visits,
      context.watch<CollectionCubit<Venue>>().items,
      now,
      monthCount: 12,
    );
    final guests = context.watch<CollectionCubit<Guest>>().items.length;
    final alerts = context
        .watch<CollectionCubit<TableAlert>>()
        .items
        .where((a) => !a.isExpiredAt(now))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? 'Guest'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const DiningSettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          AppCard(
            color: context.colors.primary,
            padding: const EdgeInsets.all(22),
            onTap: () => context.push<void>(const DiaryPage()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${countLabel(stats.visits, 'evening')} out this year',
                  style: context.text.headlineSmall?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stats.byCuisine.isEmpty
                      ? 'Your dining diary starts with the first booking.'
                      : 'Mostly ${stats.byCuisine.first.$1}, about '
                            '${usd((stats.perPerson / 100).round() * 100)} '
                            'each.',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.auto_stories_outlined,
                title: 'Dining diary',
                subtitle: countLabel(visits.length, 'entry', 'entries'),
                onTap: () => context.push<void>(const DiaryPage()),
              ),
              OptionRow(
                icon: Icons.people_outline_rounded,
                title: 'Good company',
                subtitle:
                    '${countLabel(guests, 'person', 'people')} you dine with',
                onTap: () => context.push<void>(const GuestsPage()),
              ),
              OptionRow(
                icon: Icons.notifications_active_outlined,
                title: 'Table alerts',
                subtitle: '$alerts active',
                onTap: () => context.push<void>(const AlertsPage()),
              ),
              OptionRow(
                icon: Icons.inbox_outlined,
                title: 'Inbox',
                subtitle: 'Reminders and open tables',
                onTap: () => context.push<void>(const InboxPage()),
              ),
            ],
          ),
          const SectionHeader('Your own needs'),
          Text(
            'Sent to the kitchen with every booking.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          NeedChips(
            selected: needs.toSet(),
            onToggle: context.read<PreferencesCubit>().toggleNeed,
          ),
        ],
      ),
    );
  }
}
