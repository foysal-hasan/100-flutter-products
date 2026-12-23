import 'package:pipeline_crm/core/core.dart';

import 'activity.dart';
import 'deal.dart';
import 'deal_health.dart';

enum DealSort {
  closeDate('Close date'),
  value('Highest value'),
  lastTouch('Longest idle'),
  title('Name');

  const DealSort(this.label);

  final String label;
}

class DealFilter extends Equatable {
  const DealFilter({
    this.query = '',
    this.ownerId,
    this.source,
    this.minValue = 0,
    this.atRiskOnly = false,
    this.sort = DealSort.closeDate,
  });

  final String query;
  final String? ownerId;
  final LeadSource? source;
  final double minValue;
  final bool atRiskOnly;
  final DealSort sort;

  /// Active restrictions, not counting search and sorting.
  int get count =>
      (ownerId == null ? 0 : 1) +
      (source == null ? 0 : 1) +
      (minValue > 0 ? 1 : 0) +
      (atRiskOnly ? 1 : 0);

  List<Deal> apply(
    Iterable<Deal> deals, {
    required String Function(Deal) companyName,
    required Iterable<Activity> activities,
    required DateTime now,
  }) {
    final text = query.trim().toLowerCase();
    return deals
        .where(
          (d) =>
              (text.isEmpty ||
                  '${d.title} ${companyName(d)}'.toLowerCase().contains(
                    text,
                  )) &&
              (ownerId == null || d.ownerId == ownerId) &&
              (source == null || d.source == source) &&
              d.value >= minValue &&
              (!atRiskOnly || healthIssues(d, activities, now).isNotEmpty),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          DealSort.closeDate => a.closeDate.compareTo(b.closeDate),
          DealSort.value => b.value.compareTo(a.value),
          DealSort.lastTouch => a.lastTouch.compareTo(b.lastTouch),
          DealSort.title => a.title.compareTo(b.title),
        },
      );
  }

  DealFilter withQuery(String query) => DealFilter(
    query: query,
    ownerId: ownerId,
    source: source,
    minValue: minValue,
    atRiskOnly: atRiskOnly,
    sort: sort,
  );

  @override
  List<Object?> get props => [
    query,
    ownerId,
    source,
    minValue,
    atRiskOnly,
    sort,
  ];
}
