import 'package:scanvault/core/core.dart';

import 'document.dart';

/// What can be read from the text of a scan.
class TextAnalysis {
  const TextAnalysis({
    required this.kind,
    required this.title,
    required this.tags,
    this.date,
    this.amountCents,
    this.expiresOn,
  });

  final DocumentKind kind;
  final String title;
  final List<String> tags;
  final DateTime? date;
  final int? amountCents;
  final DateTime? expiresOn;
}

const _keywords = {
  DocumentKind.receipt: ['receipt', 'cashier', 'change', 'subtotal', 'paid'],
  DocumentKind.invoice: ['invoice', 'amount due', 'bill to', 'payable'],
  DocumentKind.contract: ['agreement', 'tenant', 'parties', 'signed', 'lease'],
  DocumentKind.identity: [
    'passport',
    'licence',
    'date of birth',
    'nationality',
  ],
  DocumentKind.letter: ['dear', 'sincerely', 'regards'],
};

const _tagWords = {
  'warranty': 'warranty',
  'insurance': 'insurance',
  'tax': 'tax',
  'rent': 'rent',
  'hotel': 'travel',
  'flight': 'travel',
  'train': 'travel',
};

/// Guesses kind, title, dates, amount and tags from recognised [text].
TextAnalysis analyseText(String text) {
  final lower = text.toLowerCase();
  final lines = text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  var kind = DocumentKind.note;
  var best = 0;
  for (final MapEntry(key: candidate, value: words) in _keywords.entries) {
    final hits = words.where(lower.contains).length;
    if (hits > best) {
      kind = candidate;
      best = hits;
    }
  }

  final expiry = lines
      .where(
        (l) => RegExp(
          'expir|valid until|ends on',
          caseSensitive: false,
        ).hasMatch(l),
      )
      .map(findDate)
      .nonNulls
      .firstOrNull;
  final date = lines
      .where((l) => !RegExp('birth', caseSensitive: false).hasMatch(l))
      .map(findDate)
      .nonNulls
      .where((d) => d != expiry)
      .firstOrNull;
  final hasAmount =
      kind == DocumentKind.receipt || kind == DocumentKind.invoice;

  final name = lines.firstOrNull ?? 'Scan';
  final base = name.length > 40 ? name.substring(0, 40).trim() : name;
  final needsKind =
      kind != DocumentKind.note &&
      kind != DocumentKind.letter &&
      !base.toLowerCase().contains(kind.label.toLowerCase()) &&
      kind != DocumentKind.identity;
  return TextAnalysis(
    kind: kind,
    title: [
      base,
      if (needsKind) kind.label.toLowerCase(),
      if (hasAmount && date != null) Fmt.pattern('d MMM', date),
    ].join(' '),
    tags: {
      for (final MapEntry(key: word, value: tag) in _tagWords.entries)
        if (RegExp('\\b$word\\b').hasMatch(lower)) tag,
    }.toList(),
    date: date,
    amountCents: hasAmount ? findTotalCents(lines) : null,
    expiresOn: expiry,
  );
}

/// Amount on the last line that mentions a total, or the largest amount.
int? findTotalCents(List<String> lines) {
  int? amountIn(String line) {
    final matches = RegExp(
      r'(\d{1,3}(?:,\d{3})+|\d+)\.(\d{2})\b',
    ).allMatches(line);
    if (matches.isEmpty) return null;
    final match = matches.last;
    return int.parse(match.group(1)!.replaceAll(',', '')) * 100 +
        int.parse(match.group(2)!);
  }

  final totals = lines
      .where(
        (l) => RegExp(
          r'\b(total|amount due|to pay)\b',
          caseSensitive: false,
        ).hasMatch(l),
      )
      .map(amountIn)
      .nonNulls;
  if (totals.isNotEmpty) return totals.last;
  final all = lines.map(amountIn).nonNulls;
  return all.isEmpty ? null : all.reduce((a, b) => a > b ? a : b);
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

/// Reads `12 Mar 2026`, `2026-03-12` and `12/03/2026` (day first). Impossible
/// dates such as 31 February are ignored.
DateTime? findDate(String line) {
  DateTime? valid(int year, int month, int day) {
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }

  int number(RegExpMatch match, int group) => int.parse(match.group(group)!);
  final iso = RegExp(r'\b(\d{4})-(\d{2})-(\d{2})\b').firstMatch(line);
  if (iso != null) return valid(number(iso, 1), number(iso, 2), number(iso, 3));
  final slash = RegExp(r'\b(\d{1,2})/(\d{1,2})/(\d{4})\b').firstMatch(line);
  if (slash != null) {
    return valid(number(slash, 3), number(slash, 2), number(slash, 1));
  }
  final words = RegExp(
    r'\b(\d{1,2}) ([A-Za-z]{3})[a-z]* (\d{4})\b',
  ).firstMatch(line);
  if (words == null) return null;
  final month = _months.indexOf(words.group(2)!.toLowerCase()) + 1;
  return month == 0 ? null : valid(number(words, 3), month, number(words, 1));
}
