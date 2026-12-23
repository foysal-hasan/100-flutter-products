import 'package:currencygo/core/core.dart';

import 'currency.dart';

enum PaymentKind { card, atm, cashDesk }

/// A way to pay abroad with its hidden costs.
class PaymentOption extends Entity {
  const PaymentOption({
    required this.id,
    required this.name,
    required this.kind,
    this.feePercent = 0,
    this.markupPercent = 0,
    this.fixedUsd = 0,
  });

  @override
  final String id;
  final String name;
  final PaymentKind kind;

  /// Foreign transaction fee charged on top.
  final double feePercent;

  /// How much worse the offered rate is than the mid-market rate.
  final double markupPercent;

  /// Flat charge per payment or withdrawal, in US dollars.
  final double fixedUsd;

  /// Cost in US dollars of buying [usd] worth of foreign money.
  double costOf(double usd) => usd <= 0
      ? 0
      : usd * (1 + markupPercent / 100) * (1 + feePercent / 100) + fixedUsd;

  @override
  List<Object?> get props => [
    id,
    name,
    kind,
    feePercent,
    markupPercent,
    fixedUsd,
  ];
}

class PaymentQuote extends Equatable {
  const PaymentQuote({
    required this.option,
    required this.usd,
    required this.baseUsd,
  });

  final PaymentOption option;

  /// Everything you pay.
  final double usd;
  final double baseUsd;

  double get fee => usd - baseUsd;
  double get feeRatio => baseUsd == 0 ? 0 : fee / baseUsd;

  @override
  List<Object?> get props => [option, usd, baseUsd];
}

/// Quotes every option for a price of [amount] in [currency], cheapest first.
List<PaymentQuote> comparePayments(
  Iterable<PaymentOption> options,
  double amount,
  Currency currency,
) {
  final base = currency.rate == 0 ? 0.0 : amount / currency.rate;
  return [
    for (final option in options)
      PaymentQuote(option: option, usd: option.costOf(base), baseUsd: base),
  ]..sort((a, b) => a.usd.compareTo(b.usd));
}

/// A conversion the user kept.
class SavedConversion extends Entity {
  const SavedConversion({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.result,
    required this.date,
    this.note = '',
  });

  @override
  final String id;
  final String from;
  final String to;
  final double amount;
  final double result;
  final DateTime date;
  final String note;

  /// Relative change of the result at today's [rate] of [to] per [from].
  double drift(double rate) => result == 0 ? 0 : amount * rate / result - 1;

  @override
  List<Object?> get props => [id, from, to, amount, result, date, note];
}
