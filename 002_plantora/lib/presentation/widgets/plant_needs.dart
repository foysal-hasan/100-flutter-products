import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';

class PlantNeeds extends StatelessWidget {
  const PlantNeeds(this.plant, {super.key});

  final Plant plant;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: Gap.lg,
      children: [
        _Need(Icons.wb_sunny_outlined, 'Light', plant.lightLabel, plant.light),
        _Need(
          Icons.water_drop_outlined,
          'Water',
          plant.waterLabel,
          plant.waterNeed,
        ),
        _Need(
          Icons.air_rounded,
          'Humidity',
          plant.humidityLabel,
          plant.humidity,
        ),
        _Need(
          Icons.spa_outlined,
          '${plant.care.label} care',
          plant.tip,
          plant.care.index + 1,
        ),
      ],
    ),
  );
}

class _Need extends StatelessWidget {
  const _Need(this.icon, this.title, this.detail, this.level);

  final IconData icon;
  final String title;
  final String detail;

  /// From 1 to 3.
  final int level;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Gap.md,
    children: [
      Icon(icon, color: context.colors.primary),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleSmall),
            Text(detail, style: context.text.bodySmall),
          ],
        ),
      ),
      for (var i = 1; i <= 3; i++)
        Icon(
          Icons.circle,
          size: 11,
          color: i <= level
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
    ],
  );
}
