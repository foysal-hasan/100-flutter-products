import 'package:pipeline_crm/core/core.dart';

import 'deal.dart';

class ForecastMonth {
  const ForecastMonth(this.month, this.won, this.weighted);

  final DateTime month;
  final double won;

  /// Probability-weighted value of open deals.
  final double weighted;

  double get total => won + weighted;
}

/// Won and weighted open value in each of the next [count] months. Won deals
/// count when they closed; open deals when they are expected to.
List<ForecastMonth> monthlyForecast(
  List<Deal> deals,
  DateTime from, {
  int count = 6,
}) => [
  for (var i = 0; i < count; i++)
    () {
      final month = DateTime(from.year, from.month + i);
      bool inMonth(DateTime d) =>
          d.year == month.year && d.month == month.month;
      return ForecastMonth(
        month,
        deals
            .where(
              (d) =>
                  d.stage == DealStage.won &&
                  inMonth(d.closedAt ?? d.closeDate),
            )
            .fold(0, (sum, d) => sum + d.value),
        deals
            .where((d) => d.stage.isOpen && inMonth(d.closeDate))
            .fold(0, (sum, d) => sum + d.weightedValue),
      );
    }(),
];

/// Won deals as a share of all closed deals.
double winRate(List<Deal> deals) {
  final won = deals.where((d) => d.stage == DealStage.won).length;
  final closed = deals.where((d) => !d.stage.isOpen).length;
  return closed == 0 ? 0 : won / closed;
}

double openValue(Iterable<Deal> deals) =>
    deals.where((d) => d.stage.isOpen).fold(0, (sum, d) => sum + d.value);

double weightedOpenValue(Iterable<Deal> deals) => deals
    .where((d) => d.stage.isOpen)
    .fold(0, (sum, d) => sum + d.weightedValue);

/// Average days from creation to a win, or null without wins.
double? averageCycle(Iterable<Deal> deals) {
  final days = [
    for (final d in deals)
      if (d.stage == DealStage.won) ?d.cycleDays,
  ];
  return days.isEmpty ? null : days.reduce((a, b) => a + b) / days.length;
}

/// Lost value per reason, largest first.
List<(LossReason, double)> lossBreakdown(Iterable<Deal> deals) => [
  for (final reason in LossReason.values)
    (
      reason,
      deals
          .where((d) => d.lossReason == reason)
          .fold<double>(0, (sum, d) => sum + d.value),
    ),
].where((e) => e.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));

/// Won share per lead source, only sources with closed deals.
List<(LeadSource, double, int)> sourceWinRates(List<Deal> deals) => [
  for (final source in LeadSource.values)
    () {
      final own = deals.where((d) => d.source == source).toList();
      return (source, winRate(own), own.where((d) => !d.stage.isOpen).length);
    }(),
].where((e) => e.$3 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));

/// Spreadsheet-safe CSV of [deals].
String dealsCsv(
  Iterable<Deal> deals, {
  required String Function(Deal) company,
  required String Function(Deal) owner,
}) {
  String cell(Object? value) {
    var text = '${value ?? ''}';
    if (RegExp(r'^[=+\-@]').hasMatch(text)) text = "'$text";
    return RegExp('[",\n]').hasMatch(text)
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [
    'Deal,Company,Owner,Stage,Value,Expected close',
    for (final d in deals)
      [
        d.title,
        company(d),
        owner(d),
        d.stage.label,
        d.value.toStringAsFixed(2),
        Fmt.pattern('yyyy-MM-dd', d.closeDate),
      ].map(cell).join(','),
  ].join('\n');
}
