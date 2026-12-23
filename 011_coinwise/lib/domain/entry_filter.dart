import 'package:equatable/equatable.dart';

import 'books.dart';
import 'entry.dart';

enum EntrySort {
  newest('Newest'),
  oldest('Oldest'),
  largest('Largest'),
  smallest('Smallest');

  const EntrySort(this.label);

  final String label;

  bool get isByDate => this == newest || this == oldest;
}

/// Search and filter criteria of the activity list.
class EntryFilter extends Equatable {
  const EntryFilter({
    this.query = '',
    this.income,
    this.categoryIds = const {},
    this.walletId,
    this.minAmount,
    this.maxAmount,
    this.sort = EntrySort.newest,
    this.allTime = false,
  });

  final String query;

  /// Null shows both directions.
  final bool? income;
  final Set<String> categoryIds;
  final String? walletId;
  final double? minAmount;
  final double? maxAmount;
  final EntrySort sort;

  /// Ignores the selected month.
  final bool allTime;

  /// Criteria set in the filter sheet; search and direction are always visible.
  int get activeCount => [
    categoryIds.isNotEmpty,
    walletId != null,
    minAmount != null || maxAmount != null,
    allTime,
  ].where((active) => active).length;

  bool get isActive => activeCount > 0 || query.isNotEmpty || income != null;

  bool matches(Entry e, Books books) {
    if (income != null && e.isIncome != income) return false;
    if (categoryIds.isNotEmpty && !categoryIds.contains(e.categoryId)) {
      return false;
    }
    if (walletId != null && e.walletId != walletId) return false;
    if (minAmount != null && e.amount < minAmount!) return false;
    if (maxAmount != null && e.amount > maxAmount!) return false;
    final text =
        '${e.title} ${books.category(e.categoryId).name} ${e.note} ${e.receipt}';
    return text.toLowerCase().contains(query.trim().toLowerCase());
  }

  List<Entry> apply(Iterable<Entry> entries, Books books) =>
      entries.where((e) => matches(e, books)).toList()..sort(
        (a, b) => switch (sort) {
          EntrySort.newest => b.date.compareTo(a.date),
          EntrySort.oldest => a.date.compareTo(b.date),
          EntrySort.largest => b.amount.compareTo(a.amount),
          EntrySort.smallest => a.amount.compareTo(b.amount),
        },
      );

  EntryFilter withQuery(String query) => EntryFilter(
    query: query,
    income: income,
    categoryIds: categoryIds,
    walletId: walletId,
    minAmount: minAmount,
    maxAmount: maxAmount,
    sort: sort,
    allTime: allTime,
  );

  EntryFilter withIncome(bool? income) => EntryFilter(
    query: query,
    income: income,
    categoryIds: categoryIds,
    walletId: walletId,
    minAmount: minAmount,
    maxAmount: maxAmount,
    sort: sort,
    allTime: allTime,
  );

  @override
  List<Object?> get props => [
    query,
    income,
    categoryIds,
    walletId,
    minAmount,
    maxAmount,
    sort,
    allTime,
  ];
}
