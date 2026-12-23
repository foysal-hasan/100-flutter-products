import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../widgets/active_timer.dart';
import '../widgets/idle_timer.dart';
import '../widgets/ticking_builder.dart';
import '../widgets/timer_cards.dart';
import 'fast_settings_page.dart';
import 'updates_page.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select(
      (AccountCubit c) => c.state.user?.name.split(' ').first,
    );
    final unread = unreadUpdates(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? 'FastWindow' : 'Hi, $name'),
        actions: [
          IconButton(
            tooltip: 'Updates',
            onPressed: () => context.push<void>(const UpdatesPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const FastSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Fast>(
        builder: (context, fasts) {
          final active = fasts.where((f) => f.isActive).firstOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              TickingBuilder(
                builder: (_, now) => active == null
                    ? IdleTimer(fasts: fasts, now: now)
                    : ActiveTimer(fast: active, now: now),
              ),
              const SizedBox(height: 18),
              const WaterCard(),
              const SizedBox(height: 12),
              if (active != null) ...[
                FastNotesCard(fast: active),
                const SizedBox(height: 12),
              ],
              const ChallengePreview(),
            ],
          );
        },
      ),
    );
  }
}
