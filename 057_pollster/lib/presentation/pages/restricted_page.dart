import 'package:pollster/core/core.dart';

import '../../domain/people.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import 'member_page.dart';

/// Members the user muted or blocked.
class RestrictedPage extends StatelessWidget {
  const RestrictedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final view = context.watchPolls();
    final blocked = view.members.where((m) => view.isBlocked(m.id)).toList();
    final muted = view.members.where((m) => view.isMuted(m.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Muted and blocked')),
      body: blocked.isEmpty && muted.isEmpty
          ? const EmptyState(
              icon: Icons.diversity_1_rounded,
              title: 'Nobody here',
              message: 'Members you mute or block are listed here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                if (blocked.isNotEmpty) ...[
                  const SectionHeader('Blocked'),
                  const Text('You do not see anything they write.'),
                  for (final m in blocked) _Row(m, kind: BondKind.block),
                ],
                if (muted.isNotEmpty) ...[
                  const SectionHeader('Muted'),
                  const Text(
                    'Kept out of the spotlight, browsing and activity.',
                  ),
                  for (final m in muted) _Row(m, kind: BondKind.mute),
                ],
              ],
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.member, {required this.kind});

  final Member member;
  final BondKind kind;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 4),
    leading: Avatar(member.name, size: 42),
    title: Text(member.name),
    subtitle: Text('@${member.handle}'),
    onTap: () => context.push<void>(MemberPage(memberId: member.id)),
    trailing: TextButton(
      onPressed: () => context.setBond(member, kind, on: false),
      child: Text(kind == BondKind.block ? 'Unblock' : 'Unmute'),
    ),
  );
}
