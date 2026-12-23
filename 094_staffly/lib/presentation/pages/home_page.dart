import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_request.dart';
import '../../domain/records.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/balance_card.dart';
import '../widgets/blocks.dart';
import '../widgets/clock_card.dart';
import '../widgets/leave_tile.dart';
import '../widgets/person_bits.dart';
import 'approvals_page.dart';
import 'employee_page.dart';
import 'inbox_page.dart';
import 'news_page.dart';
import 'presence_page.dart';
import 'staffly_settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final access = context.access;
    final pending = context.leave
        .where(
          (r) =>
              r.status == LeaveStatus.pending && access.canDecide(r.employeeId),
        )
        .toList();
    final news = sortedNews(
      context.watch<CollectionCubit<Announcement>>().items,
    );
    final showCelebrations = context
        .watch<PreferencesCubit>()
        .state
        .showCelebrations;
    final celebrations = showCelebrations
        ? upcomingCelebrations(context.employees, now, days: 14)
        : const <Celebration>[];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Fmt.pattern('EEEE, d MMMM', now),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text('Hi, ${name.split(' ').first}'),
          ],
        ),
        actions: [
          const InboxButton(),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Tooltip(
              message: 'Settings',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push<void>(const StafflySettingsPage()),
                child: Avatar(name, size: 36),
              ),
            ),
          ),
        ],
      ),
      body: CollectionView<Employee>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            const ClockCard(),
            const SizedBox(height: 14),
            const BalanceCard(),
            if (pending.isNotEmpty) ...[
              SectionHeader(
                'Waiting for you (${pending.length})',
                actionLabel: 'View all',
                onAction: () => context.push<void>(const ApprovalsPage()),
              ),
              RowGroup(
                children: [
                  for (final r in pending.take(3))
                    LeaveTile(r, showPerson: true),
                ],
              ),
            ],
            SectionHeader(
              'Who is in',
              actionLabel: 'View all',
              onAction: () => context.push<void>(const PresencePage()),
            ),
            const _PresenceStrip(),
            if (news.isNotEmpty) ...[
              SectionHeader(
                'News',
                actionLabel: 'View all',
                onAction: () => context.push<void>(const NewsPage()),
              ),
              NewsCard(news.first),
            ],
            if (celebrations.isNotEmpty) ...[
              const SectionHeader('Coming up'),
              RowGroup(
                children: [
                  for (final c in celebrations.take(4))
                    PersonTile(
                      c.employee,
                      subtitle: c.kind == CelebrationKind.birthday
                          ? 'Birthday on ${Fmt.weekday(c.date)}'
                          : '${plural(c.years, 'year')} at the company on ${Fmt.dayMonth(c.date)}',
                      trailing: Icon(
                        c.kind == CelebrationKind.birthday
                            ? Icons.cake_outlined
                            : Icons.workspace_premium_outlined,
                        color: context.colors.tertiary,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresenceStrip extends StatelessWidget {
  const _PresenceStrip();

  @override
  Widget build(BuildContext context) {
    final people = context.employees
      ..sort(
        (a, b) => context
            .presence(a.id)
            .index
            .compareTo(context.presence(b.id).index),
      );
    final counts = <Presence, int>{};
    for (final e in people) {
      final p = context.presence(e.id);
      counts[p] = (counts[p] ?? 0) + 1;
    }
    final here =
        (counts[Presence.office] ?? 0) + (counts[Presence.remote] ?? 0);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: people.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, i) => InkWell(
                onTap: () =>
                    context.push<void>(EmployeePage(employeeId: people[i].id)),
                child: Column(
                  spacing: 6,
                  children: [
                    PresenceAvatar(people[i], size: 48),
                    Text(
                      people[i].name.split(' ').first,
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Muted(
              '$here working, ${counts[Presence.remote] ?? 0} of them remote, ${counts[Presence.away] ?? 0} on leave',
            ),
          ),
        ],
      ),
    );
  }
}
