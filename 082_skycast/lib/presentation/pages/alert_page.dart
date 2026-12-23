import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/alert_tile.dart';
import '../widgets/looks.dart';
import 'day_page.dart';

/// What to expect and how to prepare for one hazard.
class AlertPage extends StatelessWidget {
  const AlertPage({super.key, required this.alert});

  final WeatherAlert alert;

  void _dismiss(BuildContext context) {
    final cubit = context.read<SettingsCubit>()..dismiss(alert.id);
    context
      ..showUndo('Warning dismissed', () => cubit.restore(alert.id))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final weather = watchWeather(context, alert.cityId);
    final units = context.select((SettingsCubit c) => c.state.units);
    final color = alertColor(alert);
    return Scaffold(
      appBar: AppBar(title: Text(weather?.city.name ?? 'Warning')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _dismiss(context),
                child: const Text('Dismiss'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.push<void>(
                  DayPage(cityId: alert.cityId, date: alert.from.dateOnly),
                ),
                child: const Text('See the day'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ArtTile(
            color: color,
            seed: alert.hazard.index,
            radius: 26,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(hazardIcon(alert.hazard), size: 44, color: Colors.white),
                  const SizedBox(height: 28),
                  Text(
                    alert.isSevere ? 'Severe warning' : 'Be aware',
                    style: context.text.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    alert.hazard.label,
                    style: context.text.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                if (weather != null)
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(() {
                      final p = alertPeriod(alert, weather, units);
                      return '${p[0].toUpperCase()}${p.substring(1)}';
                    }()),
                  ),
                const Divider(indent: 16),
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: Text(alert.describe(units)),
                ),
              ],
            ),
          ),
          const SectionHeader('What to do'),
          for (final tip in alert.hazard.precautions)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 22,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(tip, style: context.text.bodyLarge)),
                ],
              ),
            ),
          Text(
            'Based on sample forecast data, not an official warning.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
