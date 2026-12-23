import 'package:petpals/core/core.dart';

import '../../domain/people.dart';
import '../../domain/pet_view.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import 'report_sheet.dart';

/// Message below a lost or found alert.
class TipTile extends StatelessWidget {
  const TipTile({super.key, required this.sighting, required this.view});

  final Sighting sighting;
  final PetView view;

  @override
  Widget build(BuildContext context) {
    final s = sighting;
    final name = context.nameOf(view, s.authorId);
    final member = view.member(s.authorId);
    final isMine = s.authorId == view.meId;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(name, size: 36),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name · ${Fmt.ago(s.at)}',
                  style: context.text.labelLarge,
                ),
                const SizedBox(height: 3),
                Text(s.text, style: context.text.bodyLarge),
                if (s.place.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Pill(s.place, icon: Icons.place_rounded),
                  ),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Tip options',
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (isMine)
                PopupMenuItem(
                  value: () => context.deleteSighting(s),
                  child: const Text('Delete'),
                )
              else ...[
                PopupMenuItem(
                  value: () => showReportSheet(
                    context,
                    target: ReportTarget.sighting,
                    targetId: s.id,
                  ),
                  child: const Text('Report'),
                ),
                if (member != null)
                  PopupMenuItem(
                    value: () => context.confirmBlock(member),
                    child: Text('Block ${member.name}'),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
