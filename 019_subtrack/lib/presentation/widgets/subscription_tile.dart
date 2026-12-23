import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../pages/subscription_detail_page.dart';
import '../tracker.dart';

String statusText(Subscription s) {
  final now = DateTime.now();
  return switch (s.state) {
    SubscriptionStatus.paused =>
      s.resumesOn == null
          ? 'Paused'
          : 'Paused until ${Fmt.dayMonth(s.resumesOn!)}',
    SubscriptionStatus.cancelled when s.replacedBy != null => 'Changed plan',
    SubscriptionStatus.cancelled =>
      s.endsOn != null && s.endsOn!.isAfter(now)
          ? 'Usable until ${Fmt.dayMonth(s.endsOn!)}'
          : 'Cancelled',
    SubscriptionStatus.active when s.inTrial(now) =>
      'Free trial, bills ${inDays(s.firstBilled)}',
    SubscriptionStatus.active => 'Renews ${inDays(s.nextRenewal(now))}',
  };
}

/// Rounded artwork standing in for a service logo.
class ServiceArt extends StatelessWidget {
  const ServiceArt({
    super.key,
    required this.name,
    required this.category,
    this.size = 46,
  });

  final String name;
  final SubscriptionCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ArtTile(
      color: Color(category.color),
      icon: categoryIcon(category),
      radius: size * 0.3,
      seed: name.length + name.codeUnitAt(0),
    ),
  );
}

class SubscriptionTile extends StatelessWidget {
  const SubscriptionTile({
    super.key,
    required this.subscription,
    this.caption,
    this.amount,
  });

  final Subscription subscription;

  /// Replaces the status line.
  final String? caption;

  /// Replaces the current price and hides the cycle.
  final double? amount;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => context.push<void>(SubscriptionDetailPage(id: s.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Opacity(
          opacity: s.isActive ? 1 : 0.6,
          child: Row(
            spacing: 12,
            children: [
              ServiceArt(name: s.name, category: s.category),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      caption ?? statusText(s),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  Text(
                    context.money(amount ?? s.currentPrice),
                    style: context.text.titleSmall,
                  ),
                  if (amount == null) Text(s.cycle.label, style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
