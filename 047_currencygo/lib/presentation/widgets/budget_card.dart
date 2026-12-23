import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/trip.dart';
import '../cubits/settings_cubit.dart';
import '../travel_context.dart';
import 'bits.dart';

/// Budget ring with today's allowance and the money left.
class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key, required this.report, required this.home});

  final TripReport report;
  final Currency home;

  @override
  Widget build(BuildContext context) {
    final trip = report.trip;
    final limit = context.watch<SettingsCubit>().state.budgetAlert / 100;
    final hasBudget = trip.budgetUsd > 0;
    final tone = report.ratio >= 1
        ? context.colors.error
        : report.ratio >= limit
        ? const Color(0xFFD97706)
        : context.colors.primary;
    final active = trip.status(report.now) == TripStatus.active;
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              if (hasBudget) ...[
                ProgressRing(
                  value: report.ratio,
                  size: 104,
                  thickness: 11,
                  color: tone,
                  child: Text(
                    Fmt.percent(report.ratio),
                    style: context.text.titleLarge,
                  ),
                ),
                const SizedBox(width: 18),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active && hasBudget ? 'Safe to spend today' : 'Spent',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        home.ofUsd(
                          active && hasBudget ? report.safeToday : report.spent,
                        ),
                        style: context.text.headlineLarge,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(switch (trip.status(report.now)) {
                      TripStatus.active =>
                        '${trip.daysLeft(report.now)} days left',
                      TripStatus.upcoming =>
                        'Starts ${Fmt.dayMonth(trip.start)}',
                      TripStatus.past => 'Ended ${Fmt.date(trip.end)}',
                    }, style: context.text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          if (active) InfoRow('Spent today', home.ofUsd(report.spentToday)),
          InfoRow('Spent in total', home.ofUsd(report.spent)),
          if (hasBudget)
            InfoRow(
              report.left < 0 ? 'Over budget' : 'Left of budget',
              home.ofUsd(report.left.abs()),
              color: report.left < 0 ? context.colors.error : null,
            ),
          if (trip.travellers > 1)
            InfoRow('Per person', home.ofUsd(report.spent / trip.travellers)),
        ],
      ),
    );
  }
}
