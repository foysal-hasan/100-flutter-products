import 'package:fastwindow/core/core.dart';

import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';

/// Ready-made plans applied to every fasting day of the week.
class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  Future<void> _apply(BuildContext context, FastingPlan plan) async {
    final cubit = context.read<CollectionCubit<DayPlan>>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await context.confirm(
      title: 'Use ${plan.ratio} all week?',
      message: 'Start times and rest days stay as they are.',
      action: 'Use plan',
    );
    if (!confirmed || !context.mounted) return;
    final before = [...cubit.items];
    context.pop<void>();
    Future<void> store(List<DayPlan> plans) =>
        Future.wait([for (final p in plans) cubit.update(p)]);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${plan.ratio} applied to your week'),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () => store(before)),
      ),
    );
    await store([
      for (final p in before) p.copyWith(fastHours: plan.fastHours),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final lengths = {
      for (final p in context.schedule)
        if (!p.isRest) p.fastHours,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          for (final plan in FastingPlan.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PlanCard(
                plan: plan,
                isUsed: lengths.length == 1 && lengths.first == plan.fastHours,
                onTap: () => _apply(context, plan),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'Fasting is not right for everyone. Speak to a clinician first if you are pregnant, have a medical condition or a history of disordered eating.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isUsed,
    required this.onTap,
  });

  final FastingPlan plan;
  final bool isUsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(18),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(plan.ratio, style: context.text.headlineMedium),
            const SizedBox(width: 12),
            Expanded(child: Text(plan.title, style: context.text.titleMedium)),
            if (isUsed)
              Icon(Icons.check_circle_rounded, color: context.colors.primary),
          ],
        ),
        const SizedBox(height: 4),
        Text(plan.summary),
        const SizedBox(height: 14),
        Row(
          spacing: 4,
          children: [
            for (var hour = 0; hour < 24; hour++)
              Expanded(
                child: Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: hour < plan.fastHours
                        ? context.colors.primary
                        : context.colors.tertiary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
