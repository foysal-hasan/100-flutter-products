import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import 'lookups.dart';

/// Shared list of things to bring.
class BringList extends StatelessWidget {
  const BringList(this.event, {super.key});

  final Meetup event;

  @override
  Widget build(BuildContext context) {
    final canClaim = event.isGoing && !event.isPast(DateTime.now());
    final open = event.items.where((i) => i.claimedBy == null).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('What to bring'),
        Card(
          child: Column(
            children: [
              for (final (i, item) in event.items.indexed) ...[
                if (i > 0) const Divider(indent: 16),
                ListTile(
                  leading: Icon(
                    item.claimedBy == null
                        ? Icons.circle_outlined
                        : Icons.check_circle_rounded,
                    color: item.claimedBy == null
                        ? context.colors.outline
                        : context.colors.tertiary,
                  ),
                  title: Text(item.label),
                  subtitle: item.claimedBy == null
                      ? null
                      : Text(context.shortNameOf(item.claimedBy!)),
                  trailing: item.claimedBy == null || item.claimedBy == me
                      ? TextButton(
                          onPressed: canClaim
                              ? () => context.read<EventsCubit>().toggleClaim(
                                  event.id,
                                  item.id,
                                )
                              : null,
                          child: Text(
                            item.claimedBy == null
                                ? 'I will bring it'
                                : 'Give back',
                          ),
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
        if (!event.isGoing && open > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              'Join the event to sign up for something.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
