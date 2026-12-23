import 'package:volunteerly/core/core.dart';

import '../../domain/field.dart';
import '../../domain/people.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../pages/member_page.dart';
import 'report_sheet.dart';

/// A finished shift somebody shared with the crew.
class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key, required this.update, required this.field});

  final CrewUpdate update;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final u = update;
    final isMine = u.memberId == field.meId;
    final name = context.nameOf(field, u.memberId);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 6, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: isMine
                      ? null
                      : () => context.push<void>(
                          MemberPage(memberId: u.memberId),
                        ),
                  child: Avatar(name, size: 38),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMine ? 'You' : name,
                        style: context.text.titleSmall,
                      ),
                      Text(
                        '${hoursText(u.hours)} h · ${u.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _UpdateMenu(update: u, field: field),
              ],
            ),
            if (u.message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Gap.md, right: 10),
                child: Text(u.message, style: context.text.bodyLarge),
              ),
            Row(
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: isMine
                      ? null
                      : () => context
                            .read<CollectionCubit<CrewUpdate>>()
                            .update(u.toggleCheer()),
                  icon: Icon(
                    u.cheered
                        ? Icons.celebration_rounded
                        : Icons.celebration_outlined,
                    size: 18,
                  ),
                  label: Text(
                    u.cheers == 0
                        ? 'Cheer'
                        : '${u.cheers} ${u.cheers == 1 ? 'cheer' : 'cheers'}',
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    Fmt.ago(u.at),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateMenu extends StatelessWidget {
  const _UpdateMenu({required this.update, required this.field});

  final CrewUpdate update;
  final Field field;

  void _delete(BuildContext context) {
    final cubit = context.read<CollectionCubit<CrewUpdate>>()
      ..remove(update.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Update deleted',
      () => cubit.add(update),
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = field.member(update.memberId);
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Update options',
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        if (update.memberId == field.meId)
          PopupMenuItem(
            value: () => _delete(context),
            child: const Text('Delete'),
          )
        else ...[
          PopupMenuItem(
            value: () => showReportSheet(
              context,
              target: ReportTarget.update,
              targetId: update.id,
            ),
            child: const Text('Report'),
          ),
          if (member != null) ...[
            PopupMenuItem(
              value: () => context.setBond(member, BondKind.mute, on: true),
              child: Text('Mute ${member.name}'),
            ),
            PopupMenuItem(
              value: () => context.confirmBlock(member),
              child: Text('Block ${member.name}'),
            ),
          ],
        ],
      ],
    );
  }
}
