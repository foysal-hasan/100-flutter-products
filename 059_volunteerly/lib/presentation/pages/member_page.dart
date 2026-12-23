import 'package:volunteerly/core/core.dart';

import '../../domain/opportunity.dart';
import '../../domain/people.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../widgets/report_sheet.dart';
import '../widgets/update_card.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final field = context.watchField();
    final member = field.member(memberId);
    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Member not found',
        ),
      );
    }
    final updates =
        field.updates
            .where((u) => u.memberId == memberId && !field.isReported(u.id))
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final hours = updates.fold<double>(0, (sum, u) => sum + u.hours);
    final causes = <Cause>{for (final u in updates) u.cause};
    final isMuted = field.isMuted(memberId);
    final isBlocked = field.isBlocked(memberId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Member options',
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
              if (!field.isReported(memberId))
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
          Center(child: Avatar(member.name, size: 84)),
          const SizedBox(height: Gap.md),
          Text(
            member.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            '@${member.handle}, helping since ${member.joinedAt.year}',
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
              title: 'You blocked this member',
              message: 'Their updates and activities stay hidden.',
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
                  child: StatTile(
                    label: 'Hours shared',
                    value: hoursText(hours),
                  ),
                ),
                Expanded(
                  child: StatTile(label: 'Shifts', value: '${updates.length}'),
                ),
                Expanded(
                  child: StatTile(label: 'Causes', value: '${causes.length}'),
                ),
              ],
            ),
            const SectionHeader('Shared with the crew'),
            if (updates.isEmpty) const Text('Nothing shared yet.'),
            for (final u in updates)
              UpdateCard(key: ValueKey(u.id), update: u, field: field),
          ],
        ],
      ),
    );
  }
}
