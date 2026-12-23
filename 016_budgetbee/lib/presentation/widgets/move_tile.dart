import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../budget_context.dart';
import 'kit.dart';

/// One recorded move with an option to reverse it.
class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.move,
    required this.envelopes,
    required this.viewedFrom,
  });

  final Move move;
  final List<Envelope> envelopes;
  final String viewedFrom;

  @override
  Widget build(BuildContext context) {
    final incoming = move.toId == viewedFrom;
    final otherId = incoming ? move.fromId : move.toId;
    final other =
        envelopes.where((e) => e.id == otherId).firstOrNull?.name ??
        'Removed envelope';
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 14, right: 4),
      leading: IconBadge(
        incoming ? Icons.south_west_rounded : Icons.north_east_rounded,
        color: context.colors.primary,
      ),
      title: Text(
        incoming ? 'From $other' : 'To $other',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(Fmt.dayMonth(move.date)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${incoming ? '+' : '-'}${context.money(move.amount)}',
            style: context.text.titleSmall,
          ),
          IconButton(
            tooltip: 'Reverse move',
            onPressed: () => context.removeWithUndo(move, 'Move reversed'),
            icon: const Icon(Icons.undo_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
