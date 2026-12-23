import 'item.dart';
import 'password.dart';

enum IssueKind {
  common(
    'Easy to guess',
    'These contain a word attackers try first.',
    'Replace them with a generated password.',
  ),
  weak(
    'Weak',
    'Short or simple passwords can be found by trying combinations.',
    'Use at least 14 random characters.',
  ),
  reused(
    'Reused',
    'One leak would open every account that shares the password.',
    'Give each account its own password.',
  ),
  old(
    'Old',
    'You have used these for a long time.',
    'Change them, starting with money and email.',
  ),
  insecure(
    'Unsafe website',
    'The saved address starts with http, so the page is not protected.',
    'Check whether the site also works with https.',
  ),
  expiring(
    'Expiring',
    'Cards or documents that have expired or will within 60 days.',
    'Add the new one when it arrives.',
  );

  const IssueKind(this.label, this.explanation, this.advice);

  final String label;
  final String explanation;
  final String advice;
}

class HealthReport {
  const HealthReport({
    required this.score,
    required this.issues,
    required this.checked,
  });

  /// Scans everything outside the trash that the user has not ignored.
  factory HealthReport.of(
    Iterable<VaultItem> all, {
    required DateTime now,
    required int maxAgeDays,
  }) {
    final items = all.where((i) => !i.isInTrash && !i.isIgnored).toList();
    final secured = items.where((i) => i.password.isNotEmpty).toList();
    final uses = <String, int>{};
    for (final item in secured) {
      uses[item.password] = (uses[item.password] ?? 0) + 1;
    }
    final issues = {
      IssueKind.common: secured.where((i) => isCommon(i.password)).toList(),
      IssueKind.weak: secured
          .where(
            (i) =>
                !isCommon(i.password) &&
                strengthOf(i.password).index < Strength.good.index,
          )
          .toList(),
      IssueKind.reused: secured.where((i) => uses[i.password]! > 1).toList(),
      IssueKind.old: secured
          .where((i) => now.difference(i.passwordChangedAt).inDays > maxAgeDays)
          .toList(),
      IssueKind.insecure: items
          .where(
            (i) => (i.fields[FieldKey.website] ?? '').toLowerCase().startsWith(
              'http://',
            ),
          )
          .toList(),
      IssueKind.expiring: items.where((i) => _expires(i, now)).toList(),
    };
    // Each password starts at 100 and loses points for its worst problems.
    var total = 0;
    for (final item in secured) {
      var points = 100;
      if (issues[IssueKind.common]!.contains(item)) points -= 80;
      if (issues[IssueKind.weak]!.contains(item)) points -= 50;
      if (issues[IssueKind.reused]!.contains(item)) points -= 40;
      if (issues[IssueKind.old]!.contains(item)) points -= 15;
      total += points < 0 ? 0 : points;
    }
    return HealthReport(
      score: secured.isEmpty ? 100 : (total / secured.length).round(),
      issues: issues,
      checked: secured.length,
    );
  }

  static bool _expires(VaultItem item, DateTime now) {
    final expiry = parseExpiry(item.fields[FieldKey.expiry] ?? '');
    return expiry != null &&
        expiry.isBefore(DateTime(now.year, now.month, now.day + 60));
  }

  /// 0 to 100.
  final int score;
  final Map<IssueKind, List<VaultItem>> issues;

  /// Number of passwords looked at.
  final int checked;

  List<IssueKind> of(VaultItem item) => [
    for (final MapEntry(:key, :value) in issues.entries)
      if (value.any((i) => i.id == item.id)) key,
  ];

  /// Distinct items with at least one problem.
  int get affected =>
      {for (final list in issues.values) ...list.map((i) => i.id)}.length;
}

String scoreLabel(int score) => switch (score) {
  >= 90 => 'Excellent',
  >= 75 => 'Good',
  >= 50 => 'Needs work',
  _ => 'At risk',
};
