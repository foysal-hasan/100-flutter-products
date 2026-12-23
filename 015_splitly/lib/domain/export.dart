import 'group.dart';
import 'tab_book.dart';

/// Spreadsheet of a group: one row per expense or payment, one column per
/// member with the change to their balance.
String groupToCsv(TabBook book, Group group) {
  String field(String v) {
    final safe = RegExp(r'^[=+\-@]').hasMatch(v) ? "'$v" : v;
    return safe.contains(RegExp('[",\n]'))
        ? '"${safe.replaceAll('"', '""')}"'
        : safe;
  }

  String money(int cents) => (cents / 100).toStringAsFixed(2);
  String day(DateTime d) => d.toIso8601String().substring(0, 10);
  final people = {
    ...group.members,
    for (final e in book.expensesOf(group.id)) ...e.shares.keys,
  };
  final rows = <(DateTime, List<String>)>[
    for (final e in book.expensesOf(group.id))
      (
        e.date,
        [
          day(e.date),
          field(e.title),
          e.category.label,
          money(e.total),
          for (final p in people) money(e.impactOn(p)),
        ],
      ),
    for (final p in book.paymentsOf(group.id))
      (
        p.date,
        [
          day(p.date),
          field('${book.nameOf(p.from)} paid ${book.nameOf(p.to)}'),
          'Payment',
          money(p.cents),
          for (final id in people)
            money(
              id == p.from
                  ? p.cents
                  : id == p.to
                  ? -p.cents
                  : 0,
            ),
        ],
      ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final balances = book.balancesIn(group);
  return [
    [
      'Date',
      'Description',
      'Category',
      'Total ${group.currency.code}',
      for (final p in people) field(book.fullNameOf(p)),
    ].join(','),
    for (final (_, cells) in rows) cells.join(','),
    [
      '',
      'Balance',
      '',
      '',
      for (final p in people) money(balances[p] ?? 0),
    ].join(','),
  ].join('\r\n');
}
