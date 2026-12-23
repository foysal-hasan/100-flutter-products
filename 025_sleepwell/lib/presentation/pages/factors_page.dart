import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/night_report.dart';
import '../widgets/night_row.dart';

/// Score with and without each habit.
class FactorsPage extends StatelessWidget {
  const FactorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nights = context.watchNights();
    final effects = factorEffects(nights, context.plan.goalHours);
    final helps = effects.where((e) => e.points >= 1).toList();
    final hurts = effects.where((e) => e.points <= -1).toList();
    final waiting = [
      for (final f in Factor.values)
        if (!effects.any((e) => e.factor == f))
          (f, nights.where((n) => n.factors.contains(f)).length),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('What affects your sleep')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'Average score on nights with a habit compared to nights without it. '
            'It shows a pattern, not proof.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final (title, group) in [
            ('Better nights', helps),
            ('Rougher nights', hurts),
          ])
            if (group.isNotEmpty) ...[
              SectionHeader(title),
              for (final e in group)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _EffectCard(e, strongest: effects.first.points.abs()),
                ),
            ],
          if (waiting.isNotEmpty) ...[
            const SectionHeader('Not enough nights yet'),
            for (final (factor, count) in waiting)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(factorIcon(factor)),
                title: Text(factor.label),
                trailing: Text('$count of 3'),
              ),
          ],
        ],
      ),
    );
  }
}

class _EffectCard extends StatelessWidget {
  const _EffectCard(this.effect, {required this.strongest});

  final FactorEffect effect;
  final double strongest;

  void _open(BuildContext context) =>
      context.push<void>(_FactorNightsPage(effect.factor));

  @override
  Widget build(BuildContext context) {
    final good = effect.points > 0;
    final tone = good ? const Color(0xFF4CC38A) : const Color(0xFFE5796B);
    return AppCard(
      onTap: () => _open(context),
      child: Column(
        children: [
          Row(
            children: [
              Icon(factorIcon(effect.factor), color: tone),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Text(
                  effect.factor.label,
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                '${good ? '+' : ''}${effect.points.round()}',
                style: context.text.titleLarge?.copyWith(color: tone),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          LinearProgressIndicator(
            value: (effect.points.abs() / strongest).clamp(0, 1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: tone,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: Gap.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Logged on ${effect.nights} nights',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactorNightsPage extends StatelessWidget {
  const _FactorNightsPage(this.factor);

  final Factor factor;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(factor.label)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        for (final n in context.watchNights())
          if (n.factors.contains(factor)) NightRow(n),
      ],
    ),
  );
}
