import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/audit.dart';
import '../../domain/deal.dart';
import '../../domain/deal_health.dart';
import '../../domain/team.dart';
import '../widgets/activity_tile.dart';
import '../widgets/audit_tile.dart';
import '../widgets/deal_card.dart';
import '../widgets/quota_card.dart';
import 'activity_form_page.dart';
import 'audit_page.dart';
import 'inbox_page.dart';
import 'search_page.dart';
import 'crm_settings_page.dart';
import 'team_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  static String _greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final deals = context.watch<CollectionCubit<Deal>>();
    final activities = context.watch<CollectionCubit<Activity>>().items;
    final mine = activities.where((a) => a.ownerId == currentMemberId);
    final groups = agenda(mine, now);
    final due = [
      ...groups[AgendaGroup.overdue]!,
      ...groups[AgendaGroup.today]!,
    ];
    final risks = dealsAtRisk(
      deals.items.where((d) => d.ownerId == currentMemberId),
      activities,
      now,
    );
    final audit = context.watch<CollectionCubit<AuditEntry>>().items.toList()
      ..sort((a, b) => b.at.compareTo(a.at));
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
            Text(
              '${_greeting(now)}, ${name.split(' ').first}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
          const InboxButton(),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Tooltip(
              message: 'Settings',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push<void>(const CrmSettingsPage()),
                child: Avatar(name, size: 34),
              ),
            ),
          ),
        ],
      ),
      body: CollectionView<Deal>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            QuotaCard(onTap: () => context.push<void>(const TeamPage())),
            SectionHeader(
              due.isEmpty ? 'Agenda' : 'Agenda (${due.length})',
              actionLabel: 'Plan activity',
              onAction: () => context.push<void>(const ActivityFormPage()),
            ),
            if (due.isEmpty)
              const AppCard(
                child: Text('Nothing due today. A good time to prospect.'),
              )
            else
              RowGroup(children: [for (final a in due) ActivityTile(a)]),
            if (risks.isNotEmpty) ...[
              SectionHeader('Needs attention (${risks.length})'),
              RowGroup(
                children: [
                  for (final (deal, issues) in risks.take(4))
                    DealRow(deal, issues: issues),
                ],
              ),
            ],
            SectionHeader(
              'Team activity',
              actionLabel: 'View all',
              onAction: () => context.push<void>(const AuditPage()),
            ),
            RowGroup(children: [for (final e in audit.take(4)) AuditTile(e)]),
          ],
        ),
      ),
    );
  }
}
