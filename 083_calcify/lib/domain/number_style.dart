import 'package:equatable/equatable.dart';

/// How results are shown. Stored values always keep full precision.
class NumberStyle extends Equatable {
  const NumberStyle({this.decimals, this.isGrouped = true});

  /// Fixed number of decimals; null shows as many as needed.
  final int? decimals;
  final bool isGrouped;

  /// Formats a result produced by `formatResult`.
  String apply(String result) {
    if (result.contains('e')) return result;
    final value = double.tryParse(result);
    if (value == null) return result;
    final text = decimals == null ? result : value.toStringAsFixed(decimals!);
    return isGrouped ? groupDigits(text) : text;
  }

  @override
  List<Object?> get props => [decimals, isGrouped];
}

/// Adds thousands separators to every number in [expression], leaving
/// decimals and names alone.
String groupDigits(String expression) => expression.replaceAllMapped(
  RegExp(r'(?<![\d.e])\d{4,}'),
  (match) => match[0]!.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ','),
);
