import 'package:fastwindow/core/core.dart';

import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';
import '../widgets/layout.dart';
import 'day_plan_sheet.dart';
import 'plans_page.dart';

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My week')),
    body: CollectionView<DayPlan>(
      builder: (context, plans) {
        final schedule = [...plans]
          ..sort((a, b) => a.weekday.compareTo(b.weekday));
        final fasting = schedule.where((p) => !p.isRest);
        final hours = fasting.fold<int>(0, (s, p) => s + p.fastHours);
        final conflicts = scheduleConflicts(schedule);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            AppCard(
              child: MetricGrid(
                metrics: [
                  Metric(label: 'Fasts a week', value: '${fasting.length}'),
                  Metric(
                    label: 'Average',
                    value: fasting.isEmpty
                        ? '--'
                        : '${(hours / fasting.length).toStringAsFixed(1)} h',
                  ),
                  Metric(
                    label: 'Rest days',
                    value: '${schedule.length - fasting.length}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            InfoRow(
              leading: const TintedIcon(Icons.auto_awesome_rounded),
              title: 'Use a ready-made plan',
              subtitle: 'From 12:12 to 18:6, applied to the whole week',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const PlansPage()),
            ),
            const SectionHeader('Fast starting on'),
            for (final plan in schedule)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DayRow(
                  plan: plan,
                  hasConflict: conflicts.contains(plan.weekday),
                ),
              ),
            const SizedBox(height: 6),
            const _Legend(),
          ],
        );
      },
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.plan, required this.hasConflict});

  final DayPlan plan;
  final bool hasConflict;

  @override
  Widget build(BuildContext context) {
    final isToday = plan.weekday == DateTime.now().weekday;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.sheet<void>((_) => DayPlanSheet(plan: plan)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  weekdayNames[plan.weekday - 1],
                  style: context.text.titleMedium?.copyWith(
                    color: isToday ? context.colors.primary : null,
                  ),
                ),
              ),
              Text(
                plan.isRest
                    ? 'Rest'
                    : '${plan.fastHours} h, ${clockOf(plan.startMinutes)} to ${clockOf(plan.endMinutes)}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 12,
            child: CustomPaint(
              size: Size.infinite,
              painter: _WindowPainter(
                plan: plan,
                fasting: context.colors.primary,
                eating: context.colors.tertiary.withValues(alpha: 0.24),
              ),
            ),
          ),
          if (hasConflict) ...[
            const SizedBox(height: 8),
            Text(
              'Still running when the next fast starts',
              style: context.text.labelMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Noon to noon, so an overnight fast is one block.
class _WindowPainter extends CustomPainter {
  const _WindowPainter({
    required this.plan,
    required this.fasting,
    required this.eating,
  });

  final DayPlan plan;
  final Color fasting;
  final Color eating;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(6);
    canvas
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, radius))
      ..drawRect(Offset.zero & size, Paint()..color = eating);
    if (plan.isRest) return;
    final from = (plan.startMinutes - 720) / 1440 * size.width;
    final width = plan.fastHours / 24 * size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(from, 0, width, size.height),
        radius,
      ),
      Paint()..color = fasting,
    );
  }

  @override
  bool shouldRepaint(_WindowPainter old) =>
      old.plan != plan || old.fasting != fasting;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (label, color) in [
        ('Fasting', context.colors.primary),
        ('Eating', context.colors.tertiary.withValues(alpha: 0.4)),
      ]) ...[
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label, style: context.text.bodySmall),
        const SizedBox(width: 16),
      ],
      const Spacer(),
      Text('Bars run from noon to noon', style: context.text.bodySmall),
    ],
  );
}
