import 'package:petpals/core/core.dart';

import '../../domain/people.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/report_sheet.dart';
import 'alert_page.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final member = view.member(memberId);
    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Neighbour not found',
        ),
      );
    }
    final isMuted = view.isMuted(memberId);
    final isBlocked = view.isBlocked(memberId);
    final alerts =
        view.alerts
            .where((a) => a.authorId == memberId && !view.isReported(a.id))
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final tips = view.sightings.where((s) => s.authorId == memberId).length;
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Neighbour options',
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (!isBlocked)
                PopupMenuItem(
                  value: () =>
                      context.setBond(member, BondKind.mute, on: !isMuted),
                  child: Text(isMuted ? 'Unmute' : 'Mute'),
                ),
              PopupMenuItem(
                value: () => isBlocked
                    ? context.setBond(member, BondKind.block, on: false)
                    : context.confirmBlock(member),
                child: Text(isBlocked ? 'Unblock' : 'Block'),
              ),
              if (!view.isReported(memberId))
                PopupMenuItem(
                  value: () => showReportSheet(
                    context,
                    target: ReportTarget.member,
                    targetId: memberId,
                  ),
                  child: const Text('Report'),
                ),
            ],
          ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Center(child: Avatar(member.name, size: 88)),
          const SizedBox(height: Gap.md),
          Text(
            member.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            '@${member.handle}, neighbour since ${member.joinedAt.year}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            member.bio,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          if (isBlocked) ...[
            const EmptyState(
              icon: Icons.block_rounded,
              title: 'You blocked this neighbour',
              message: 'Their alerts and tips stay hidden.',
            ),
            OutlinedButton(
              onPressed: () =>
                  context.setBond(member, BondKind.block, on: false),
              child: const Text('Unblock'),
            ),
          ] else ...[
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: StatTile(label: 'Alerts', value: '${alerts.length}'),
                ),
                Expanded(
                  child: StatTile(label: 'Tips given', value: '$tips'),
                ),
              ],
            ),
            const SectionHeader('Alerts'),
            if (alerts.isEmpty) const Text('No alerts. All pets at home.'),
            for (final a in alerts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SizedBox.square(
                  dimension: 48,
                  child: PetFace(
                    species: a.species,
                    color: a.color,
                    label: a.title,
                    seed: a.title.length,
                    radius: 14,
                  ),
                ),
                title: Text(a.title),
                subtitle: Text(
                  '${a.isActive
                      ? a.isLost
                            ? 'Lost'
                            : 'Found'
                      : 'Back home'}, ${Fmt.ago(a.at)}',
                ),
                onTap: () => context.push<void>(AlertPage(alertId: a.id)),
              ),
          ],
        ],
      ),
    );
  }
}
