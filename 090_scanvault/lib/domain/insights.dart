import 'document.dart';

class VaultInsights {
  VaultInsights(Iterable<ScanDocument> documents, this.now)
    : documents = documents.where((d) => !d.isDeleted).toList();

  final List<ScanDocument> documents;
  final DateTime now;

  int get pages => documents.fold(0, (sum, d) => sum + d.pages.length);

  /// Documents per kind, largest first, without empty kinds.
  Map<DocumentKind, int> get byKind {
    final counts = {
      for (final kind in DocumentKind.values)
        kind: documents.where((d) => d.kind == kind).length,
    }..removeWhere((_, count) => count == 0);
    return Map.fromEntries(
      counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  /// Receipt and invoice totals per month, oldest first.
  List<(DateTime, int)> spending({int months = 6}) => [
    for (var back = months - 1; back >= 0; back--)
      (
        DateTime(now.year, now.month - back),
        documents
            .where(
              (d) =>
                  d.amountCents != null &&
                  DateTime(d.createdAt.year, d.createdAt.month) ==
                      DateTime(now.year, now.month - back),
            )
            .fold(0, (sum, d) => sum + d.amountCents!),
      ),
  ];
}

/// Documents that expire within [warnDays] or already have, soonest first.
List<ScanDocument> expiring(
  Iterable<ScanDocument> documents,
  DateTime now, {
  required int warnDays,
}) => [
  for (final document in documents)
    if (document.isVisible)
      if (document.daysLeft(now) case final days? when days <= warnDays)
        document,
]..sort((a, b) => a.expiresOn!.compareTo(b.expiresOn!));
