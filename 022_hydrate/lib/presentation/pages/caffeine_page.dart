import 'package:hydrate/core/core.dart';

import '../../domain/hydration_book.dart';
import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/drink_tile.dart';

/// Caffeine today, what is still active and when it clears.
class CaffeinePage extends StatelessWidget {
  const CaffeinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final book = context.watchBook();
    final prefs = context.watch<PrefsCubit>().state;
    final today = book.caffeineOn(now);
    final limit = prefs.caffeineLimit;
    final active = activeCaffeine(book, now);
    final clear = caffeineClearAt(book, now);
    final start = now.dateOnly.add(const Duration(hours: 6));
    final curve = [
      for (var hour = 0; hour <= 20; hour++)
        activeCaffeine(book, start.add(Duration(hours: hour))),
    ];
    var bed = DateTime(now.year, now.month, now.day, 0, prefs.rhythm.sleep);
    if (prefs.rhythm.sleep < prefs.rhythm.wake) {
      bed = DateTime(now.year, now.month, now.day + 1, 0, prefs.rhythm.sleep);
    }
    final atBed = activeCaffeine(book, bed).round();
    final sources = [
      for (final d in book.on(now))
        if (book.of(d).caffeine > 0) d,
    ];
    final week = [
      for (var i = 6; i >= 0; i--)
        (daysBefore(now, i), book.caffeineOn(daysBefore(now, i))),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Caffeine')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('$today mg', style: context.text.displaySmall),
              ),
              Text(
                'limit $limit mg',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          LinearProgressIndicator(
            value: (today / limit).clamp(0, 1),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: today > limit
                ? context.colors.error
                : context.colors.tertiary,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            today > limit
                ? '${today - limit} mg over your limit'
                : '${limit - today} mg left today',
            style: context.text.bodyMedium?.copyWith(
              color: today > limit
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('In your body'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${active.round()} mg active now',
                  style: context.text.titleLarge,
                ),
                Text(
                  clear == null
                      ? 'Low enough for good sleep'
                      : 'Below 50 mg around ${Fmt.time(clear)}'
                            '${clear.isSameDay(now) ? '' : ' tomorrow'}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                LineChart(
                  values: curve,
                  color: context.colors.tertiary,
                  height: 130,
                  labels: const ['06', '11', '16', '21', '02'],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Row(
              children: [
                Icon(
                  Icons.bedtime_outlined,
                  color: atBed > 50
                      ? context.colors.tertiary
                      : context.colors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    atBed > 50
                        ? 'About $atBed mg will still be active at bedtime. '
                              'Switch to decaf from here.'
                        : 'You are on track for about $atBed mg at bedtime.',
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('This week'),
          BarChart(
            height: 130,
            color: context.colors.tertiary,
            highlight: 6,
            format: (v) => v == 0 ? '' : '${v.round()}',
            points: [
              for (final (day, mg) in week)
                ChartPoint(Fmt.pattern('E', day), mg.toDouble()),
            ],
          ),
          if (sources.isNotEmpty) ...[
            const SectionHeader('From today'),
            for (final drink in sources) DrinkTile(drink),
          ],
          const SizedBox(height: Gap.lg),
          Text(
            'Estimated with a five-hour half-life. People vary a lot.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
