import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/alert_tile.dart';
import '../widgets/looks.dart';
import 'rule_form.dart';

/// Hazards for saved places and the user's own watches.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Warnings'),
            Tab(text: 'My watches'),
          ],
        ),
      ),
      body: const TabBarView(children: [_Warnings(), _Watches()]),
    ),
  );
}

class _Warnings extends StatelessWidget {
  const _Warnings();

  @override
  Widget build(BuildContext context) {
    final days = context.select((SettingsCubit c) => c.state.alertDays);
    final alerts = watchAlerts(context);
    if (alerts.isEmpty) {
      return EmptyState(
        icon: Icons.verified_user_outlined,
        title: 'No warnings',
        message: 'Nothing dangerous in your places for the next $days days.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemCount: alerts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => AlertTile(alerts[i]),
    );
  }
}

class _Watches extends StatelessWidget {
  const _Watches();

  @override
  Widget build(BuildContext context) => CollectionView<WatchRule>(
    empty: EmptyState(
      icon: Icons.visibility_outlined,
      title: 'Nothing watched yet',
      message:
          'Ask SkyCast to look for the first frost, a warm day or a dry spell.',
      actionLabel: 'New watch',
      onAction: () => context.push<void>(const RuleFormPage()),
    ),
    builder: (context, rules) => ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        for (final rule in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _WatchCard(rule),
          ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () => context.push<void>(const RuleFormPage()),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New watch'),
        ),
      ],
    ),
  );
}

String describeRule(WatchRule rule, Units units) =>
    '${rule.metric.label} ${rule.isAbove ? 'above' : 'below'} '
    '${formatMetric(rule.threshold, rule.metric, units)}';

class _WatchCard extends StatelessWidget {
  const _WatchCard(this.rule);

  final WatchRule rule;

  @override
  Widget build(BuildContext context) {
    final city = context.watch<CollectionCubit<City>>().byId(rule.cityId);
    final weather = watchWeather(context, rule.cityId);
    final units = context.select((SettingsCubit c) => c.state.units);
    final match = weather == null
        ? null
        : rule.nextMatch(weather.forecast, weather.local);
    final result = rule.isPaused
        ? 'Paused'
        : match == null
        ? 'Not in the next 10 days'
        : '${dayName(match.time, weather!.local)} at ${units.time(match.time)}, '
              '${formatMetric(metricValue(match, rule.metric), rule.metric, units)}';
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      onTap: () => context.push<void>(RuleFormPage(rule: rule)),
      child: Row(
        children: [
          IconBadge(metricIcon(rule.metric)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(describeRule(rule, units), style: context.text.titleSmall),
                Text(
                  city?.name ?? 'Unknown place',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result,
                  style: context.text.labelMedium?.copyWith(
                    color: match == null
                        ? context.colors.onSurfaceVariant
                        : context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: !rule.isPaused,
            onChanged: (v) => context.read<CollectionCubit<WatchRule>>().update(
              rule.copyWith(isPaused: !v),
            ),
          ),
        ],
      ),
    );
  }
}
