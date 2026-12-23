import 'package:packlight/core/core.dart';

import '../../domain/checks.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import '../pages/bags_page.dart';
import '../pages/checks_page.dart';
import '../pages/tasks_page.dart';
import 'suitcase.dart';

/// X-rays of all bags plus shortcuts to the checks and tasks.
class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.trip, required this.issues});

  final Trip trip;
  final List<Issue> issues;

  @override
  Widget build(BuildContext context) {
    final open = trip.tasks.where((t) => !t.isDone).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          onTap: () => context.push<void>(BagsPage(tripId: trip.id)),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${dateRange(trip)}, ${plural(trip.nights, 'night')}',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final bag in trip.luggage.take(3))
                    Flexible(
                      child: Column(
                        children: [
                          SuitcaseXray(
                            trip: trip,
                            bag: bag,
                            height: bag.kind == LuggageKind.personal ? 98 : 124,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.unit.large(trip.gramsOf(bag)),
                            style: context.text.titleMedium?.copyWith(
                              color: trip.spareOf(bag) < 0
                                  ? context.colors.error
                                  : null,
                            ),
                          ),
                          Text(
                            'of ${context.unit.large(bag.limitGrams)}',
                            maxLines: 1,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: _Shortcut(
                icon: issues.isEmpty
                    ? Icons.verified_user_outlined
                    : Icons.gpp_maybe_outlined,
                label: 'Airport check',
                value: issues.isEmpty
                    ? 'All good'
                    : plural(issues.length, 'problem'),
                color: issues.isEmpty ? null : context.colors.error,
                page: ChecksPage(tripId: trip.id),
              ),
            ),
            Expanded(
              child: _Shortcut(
                icon: Icons.checklist_rounded,
                label: 'Before you go',
                value: open == 0 ? 'All done' : '$open open',
                page: TasksPage(tripId: trip.id),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.value,
    required this.page,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget page;
  final Color? color;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: () => context.push<void>(page),
    child: Row(
      children: [
        Icon(icon, color: color ?? context.colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                value,
                maxLines: 1,
                style: context.text.bodySmall?.copyWith(
                  color: color ?? context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
