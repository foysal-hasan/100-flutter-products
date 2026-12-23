import 'dart:math' as math;

import 'package:coinwise/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/category.dart';
import '../books_context.dart';
import 'category_icon.dart';

extension BudgetLevelStyle on BudgetLevel {
  Color color(BuildContext context) => switch (this) {
    BudgetLevel.onTrack => context.colors.primary,
    BudgetLevel.warning => const Color(0xFFD9822B),
    BudgetLevel.over => context.colors.error,
  };
}

/// Usage bar with a marker for today, so overspending pace is visible.
class BudgetBar extends StatelessWidget {
  const BudgetBar({
    super.key,
    required this.ratio,
    required this.color,
    this.pace,
    this.height = 10,
  });

  final double ratio;
  final Color color;

  /// Elapsed share of the period, from 0 to 1.
  final double? pace;
  final double height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      height: height + 6,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(height),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (_, t, _) => Container(
              width: math.max(height, constraints.maxWidth * t),
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
          if (pace != null && pace! < 1)
            Positioned(
              left: constraints.maxWidth * pace!,
              child: Container(
                width: 2,
                height: height + 6,
                color: context.colors.onSurface,
              ),
            ),
        ],
      ),
    ),
  );
}

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.status,
    required this.category,
    required this.pace,
    required this.onTap,
  });

  final BudgetStatus status;
  final Category category;
  final double pace;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final tone = status.level.color(context);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              CategoryIcon(category, size: 38),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      '${prefs.money(status.spent)} of '
                      '${prefs.money(status.available, whole: true)}',
                      style: muted,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    prefs.money(status.remaining.abs()),
                    style: context.text.titleSmall?.copyWith(color: tone),
                  ),
                  Text(status.remaining < 0 ? 'over' : 'left', style: muted),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          BudgetBar(ratio: status.ratio, color: tone, pace: pace),
        ],
      ),
    );
  }
}
