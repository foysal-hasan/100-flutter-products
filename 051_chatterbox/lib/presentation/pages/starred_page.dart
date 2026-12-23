import 'package:chatterbox/core/core.dart';

import '../../domain/inbox.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/message_hit_tile.dart';
import '../widgets/names.dart';

/// Starred messages of every chat. Swipe one away to remove its star.
class StarredPage extends StatelessWidget {
  const StarredPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MessengerCubit>();
    final hits = searchMessages(
      cubit.items,
      now: DateTime.now(),
      filter: SearchFilter.starred,
      blocked: context.watch<SafetyCubit>().isBlocked,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Starred')),
      body: hits.isEmpty
          ? const EmptyState(
              icon: Icons.star_outline_rounded,
              title: 'Nothing starred',
              message:
                  'Hold a message and choose Star to keep it within reach.',
            )
          : ListView(
              children: [
                for (final hit in hits)
                  Dismissible(
                    key: ValueKey('star_${hit.message.id}'),
                    background: ColoredBox(color: context.colors.primary),
                    onDismissed: (_) {
                      void toggle() =>
                          cubit.toggleStar(hit.chat.id, hit.message.id);
                      toggle();
                      showUndo(
                        ScaffoldMessenger.of(context),
                        'Star removed',
                        toggle,
                      );
                    },
                    child: MessageHitTile(
                      hit,
                      title: context.titleOf(hit.chat),
                    ),
                  ),
              ],
            ),
    );
  }
}
