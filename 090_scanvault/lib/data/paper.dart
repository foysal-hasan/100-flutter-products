import 'package:scanvault/core/core.dart';

/// Builders for the text of sample sheets, in the markup of `DocPage.lines`.
abstract final class Paper {
  static String _money(int cents) => (cents / 100).toStringAsFixed(2);

  static List<String> receipt(
    String shop,
    String street,
    DateTime date,
    List<(String, int)> items, {
    String footer = 'Thank you. Keep this receipt.',
  }) {
    final total = items.fold(0, (sum, item) => sum + item.$2);
    return [
      '# $shop',
      street,
      'Receipt, ${Fmt.date(date)}',
      '---',
      for (final (name, cents) in items) '$name | ${_money(cents)}',
      '---',
      'Subtotal | ${_money(total)}',
      '# TOTAL | ${_money(total)}',
      'Paid by card',
      '---',
      footer,
    ];
  }

  static List<String> invoice(
    String sender,
    String number,
    DateTime date,
    List<(String, int)> items,
  ) => [
    '# $sender',
    'Invoice $number | ${Fmt.date(date)}',
    'Bill to: Alex Morgan, 27 Juniper Lane',
    '---',
    for (final (name, cents) in items) '$name | ${_money(cents)}',
    '---',
    '# Amount due | '
        '${_money(items.fold(0, (sum, item) => sum + item.$2))}',
    'Payable within 14 days by bank transfer.',
    'Please quote the invoice number.',
  ];

  static List<String> card(
    String title,
    String name,
    String number, {
    required DateTime expires,
    String extra = '',
  }) => [
    '@card',
    '# $title',
    name,
    'No. $number',
    'Date of birth 14 May 1991',
    'Expires ${Fmt.date(expires)}',
    if (extra.isNotEmpty) extra,
  ];

  static List<String> agreement(
    String title,
    List<String> parties,
    DateTime date,
    List<String> clauses, {
    int page = 1,
  }) => [
    '# $title',
    if (page == 1) ...[
      'Agreement dated ${Fmt.date(date)} between the parties:',
      for (final party in parties) '- $party',
      '---',
    ],
    for (final (i, clause) in clauses.indexed)
      '${(page - 1) * 4 + i + 1}. $clause',
    if (page > 1) ...['---', 'Signed | Signed', '', '', parties.join(' | ')],
  ];

  static List<String> letter(
    String sender,
    DateTime date,
    String greeting,
    List<String> paragraphs,
    String signOff,
  ) => [
    '# $sender',
    Fmt.date(date),
    '',
    greeting,
    '',
    for (final paragraph in paragraphs) ...[paragraph, ''],
    'Kind regards,',
    signOff,
  ];

  static List<String> note(String title, List<String> points) => [
    '# $title',
    for (final point in points) '- $point',
  ];
}
