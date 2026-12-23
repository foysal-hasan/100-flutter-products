import 'activity.dart';
import 'deal.dart';

enum HealthIssue {
  pastClose('Close date passed'),
  idle('No contact lately'),
  noNextStep('No next step');

  const HealthIssue(this.label);

  final String label;
}

/// Reasons an open deal needs attention, most serious first.
List<HealthIssue> healthIssues(
  Deal deal,
  Iterable<Activity> activities,
  DateTime now,
) => [
  if (deal.stage.isOpen) ...[
    if (deal.isPastClose(now)) HealthIssue.pastClose,
    if (deal.isIdle(now)) HealthIssue.idle,
    if (!activities.any((a) => a.dealId == deal.id && !a.done))
      HealthIssue.noNextStep,
  ],
];

/// Deals with problems, the most valuable first.
List<(Deal, List<HealthIssue>)> dealsAtRisk(
  Iterable<Deal> deals,
  Iterable<Activity> activities,
  DateTime now,
) => [
  for (final deal in deals)
    if (healthIssues(deal, activities, now) case final issues
        when issues.isNotEmpty)
      (deal, issues),
]..sort((a, b) => b.$1.value.compareTo(a.$1.value));
