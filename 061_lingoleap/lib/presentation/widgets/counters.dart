import 'package:lingoleap/core/core.dart';

import '../../domain/learner.dart';
import '../pages/inbox_page.dart';
import '../pages/shop_page.dart';
import '../pages/streak_page.dart';
import '../study_context.dart';
import 'palette.dart';

/// Streak, gems and hearts. Each opens its page.
class CounterBar extends StatelessWidget {
  const CounterBar({super.key, required this.learner});

  final Learner learner;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: _Counter(
            icon: Icons.local_fire_department_rounded,
            color: learner.xpOn(now) > 0
                ? context.colors.tertiary
                : context.colors.onSurfaceVariant,
            value: learner.streakAt(now),
            label: 'Streak',
            onTap: () => context.push<void>(const StreakPage()),
          ),
        ),
        Expanded(
          child: _Counter(
            icon: Icons.diamond_rounded,
            color: gemColor,
            value: learner.gems,
            label: 'Gems',
            onTap: () => context.push<void>(const ShopPage()),
          ),
        ),
        Expanded(
          child: _Counter(
            icon: Icons.favorite_rounded,
            color: context.colors.error,
            value: learner.heartsAt(now),
            label: 'Hearts',
            onTap: () => context.push<void>(const ShopPage()),
          ),
        ),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    button: true,
    child: Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(icon, size: 20, color: color),
              Text('$value', style: context.text.titleMedium),
            ],
          ),
        ),
      ),
    ),
  );
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  Future<void> _open(BuildContext context) async {
    final tab = await context.push<int>(const InboxPage());
    if (tab != null && context.mounted) AppShell.goTo(context, tab);
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watchUnreadNotices;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => _open(context),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
