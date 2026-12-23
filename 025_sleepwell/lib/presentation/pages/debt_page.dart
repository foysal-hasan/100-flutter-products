import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/moon.dart';

class DebtPage extends StatelessWidget {
  const DebtPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final plan = context.plan;
    final nights = context.watchNights();
    final naps = context.watchNaps();
    final debt = context.watchDebt();
    final tonight = context.watchTonight();
    final curve = debtCurve(nights, naps, plan.goalMinutes, now);
    final from = DateTime(now.year, now.month, now.day - 13);
    final recent = nights.where((n) => !n.wakeTime.isBefore(from)).toList();
    final level = debt < 60
        ? 'Well rested'
        : debt < 300
        ? 'A little behind'
        : 'Running low';
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep debt')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hoursMinutes(Duration(minutes: debt)),
                        style: context.text.displaySmall,
                      ),
                    ),
                    Pill(
                      level,
                      color: debt < 60
                          ? const Color(0xFF4CC38A)
                          : context.amber,
                    ),
                  ],
                ),
                Text(
                  'Owed over two weeks against your '
                  '${hoursMinutes(Duration(minutes: plan.goalMinutes))} goal',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                LineChart(
                  values: curve,
                  height: 120,
                  color: context.amber,
                  labels: [Fmt.dayMonth(from), Fmt.dayMonth(now)],
                ),
              ],
            ),
          ),
          if (tonight.extraMinutes > 0) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.bedtime_rounded, color: context.colors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Tonight is planned ${tonight.extraMinutes} min longer. '
                      'Be in bed by ${Fmt.time(tonight.bedtime)}.',
                      style: context.text.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('Night by night'),
          for (final n in recent)
            _Balance(
              n,
              minutes:
                  n.asleep.inMinutes +
                  naps
                      .where((p) => p.start.isSameDay(n.wakeTime))
                      .fold<int>(0, (s, p) => s + p.minutes) -
                  plan.goalMinutes,
              napped: naps.any((p) => p.start.isSameDay(n.wakeTime)),
            ),
        ],
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance(this.night, {required this.minutes, required this.napped});

  final Night night;

  /// Above or below the goal, naps included.
  final int minutes;
  final bool napped;

  @override
  Widget build(BuildContext context) {
    final tone = minutes >= 0 ? const Color(0xFF4CC38A) : context.amber;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              Fmt.weekday(night.wakeTime),
              style: context.text.bodyMedium,
            ),
          ),
          Expanded(
            child: Text(
              '${hoursMinutes(night.asleep)}${napped ? ' + nap' : ''}',
              style: context.text.titleSmall,
            ),
          ),
          Text(
            '${minutes >= 0 ? '+' : '-'}${minutes.abs()} min',
            style: context.text.titleSmall?.copyWith(color: tone),
          ),
        ],
      ),
    );
  }
}
