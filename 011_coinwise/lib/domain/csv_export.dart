import 'books.dart';
import 'entry.dart';

/// Renders [entries] as RFC 4180 CSV with signed amounts.
String entriesToCsv(Iterable<Entry> entries, Books books) => [
  'Date,Description,Category,Account,Amount,Receipt,Note',
  for (final e in entries)
    [
      '${e.date.year}-${_two(e.date.month)}-${_two(e.date.day)}',
      _field(e.title),
      _field(books.category(e.categoryId).name),
      _field(books.walletName(e.walletId)),
      e.signedAmount.toStringAsFixed(2),
      _field(e.receipt),
      _field(e.note),
    ].join(','),
].join('\r\n');

String _two(int n) => n.toString().padLeft(2, '0');

/// Quotes separators, and neutralises text a spreadsheet would run as a
/// formula.
String _field(String value) {
  final safe = RegExp(r'^[=+\-@]').hasMatch(value) ? "'$value" : value;
  return RegExp('[",\r\n]').hasMatch(safe)
      ? '"${safe.replaceAll('"', '""')}"'
      : safe;
}
