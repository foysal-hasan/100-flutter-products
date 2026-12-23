import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../pages/people_page.dart';
import '../pages/review_page.dart';
import '../tracker.dart';
import 'kit.dart';

/// Short prompts that lead to the review and to open shares.
class Nudges extends StatelessWidget {
  const Nudges({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final subscriptions = context.watchAll<Subscription>();
    final checks = context.watchAll<UsageCheck>();
    final review = needsReview(subscriptions, checks, now).length;
    final idle = sumMoney(
      unused(subscriptions, checks).map((s) => s.yearlyCost),
    );
    final owed = sumMoney(
      context.watchAll<Person>().map(
        (p) => PersonBalance(
          p,
          subscriptions,
          context.watchAll<Settlement>(),
          now,
        ).open,
      ),
    );
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: _Nudge(
            icon: Icons.content_cut_rounded,
            color: context.colors.primary,
            title: idle > 0
                ? '${context.money(idle, decimals: 0)} a year'
                : 'Check up',
            body: idle > 0
                ? 'hardly used'
                : review == 0
                ? 'You use what you pay for'
                : '$review to go through',
            onTap: () => context.push<void>(const ReviewPage()),
          ),
        ),
        Expanded(
          child: _Nudge(
            icon: Icons.group_rounded,
            color: categoryTone(context, SubscriptionCategory.music),
            title: owed > 0 ? context.money(owed) : 'Sharing',
            body: owed > 0 ? 'to collect from others' : 'Split costs fairly',
            onTap: () => context.push<void>(const PeoplePage()),
          ),
        ),
      ],
    );
  }
}

class _Nudge extends StatelessWidget {
  const _Nudge({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon, color: color, size: 36),
        const SizedBox(height: 10),
        FittedBox(child: Text(title, style: context.text.titleMedium)),
        Text(
          body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
