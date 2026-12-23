import 'package:meetcircle/core/core.dart';

import '../../domain/host_stats.dart';
import '../../domain/member.dart';
import '../widgets/event_tile.dart';
import '../widgets/events_view.dart';
import '../widgets/lookups.dart';
import 'event_form_page.dart';
import 'meet_settings_page.dart';
import 'profile_form_page.dart';

/// Profile and the hosting dashboard.
class MePage extends StatefulWidget {
  const MePage({super.key});

  @override
  State<MePage> createState() => _MePageState();
}

class _MePageState extends State<MePage> {
  bool _showsPast = false;

  @override
  Widget build(BuildContext context) {
    final profile = context.select((MembersCubit c) => c.byId(me));
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const MeetSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: EventsView(
        builder: (context, all) {
          final now = DateTime.now();
          final hosted =
              all
                  .where((e) => e.isHosting && e.isPast(now) == _showsPast)
                  .toList()
                ..sort(
                  (a, b) => _showsPast
                      ? b.startsAt.compareTo(a.startsAt)
                      : a.startsAt.compareTo(b.startsAt),
                );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              if (profile != null)
                AppCard(
                  onTap: () =>
                      context.push<void>(ProfileFormPage(profile: profile)),
                  child: Row(
                    children: [
                      Avatar(name, size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: context.text.titleLarge),
                            Text(profile.bio, style: context.text.bodyMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Lives in ${profile.area.label}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 20),
                    ],
                  ),
                ),
              const SectionHeader('As a host'),
              _HostSummary(HostStats.of(all, now)),
              SectionHeader(
                'Your events',
                actionLabel: 'Host another',
                onAction: () => context.push<void>(const EventFormPage()),
              ),
              ChoiceChips<bool>(
                values: const [false, true],
                selected: _showsPast,
                labelOf: (past) => past ? 'Past' : 'Upcoming',
                onSelected: (v) => setState(() => _showsPast = v),
              ),
              const SizedBox(height: 14),
              if (hosted.isEmpty)
                const EmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'Nothing hosted yet',
                  message: 'It takes a place, a time and one good idea.',
                ),
              for (final event in hosted)
                EventTile(event, showsDistance: false),
            ],
          );
        },
      ),
    );
  }
}

class _HostSummary extends StatelessWidget {
  const _HostSummary(this.stats);

  final HostStats stats;

  @override
  Widget build(BuildContext context) {
    if (stats.hosted == 0) {
      return const Text('Numbers show up after your first event.');
    }
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              ProgressRing(
                size: 92,
                thickness: 11,
                color: context.colors.tertiary,
                value: stats.showRate,
                child: Text(
                  Fmt.percent(stats.showRate),
                  style: context.text.titleMedium,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('showed up', style: context.text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.guests} guests over ${stats.hosted} '
                      '${stats.hosted == 1 ? 'event' : 'events'}, with '
                      '${Fmt.percent(stats.fillRate)} of seats taken.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: '${stats.reviewCount} reviews',
                  value: stats.rating?.toStringAsFixed(1) ?? 'None',
                ),
              ),
              Expanded(
                child: _Figure(
                  label: 'collected at the door',
                  value: Fmt.money(stats.earnedCents / 100),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: context.text.titleLarge),
      Text(
        label,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
