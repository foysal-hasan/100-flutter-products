import 'package:currencygo/core/core.dart';

import '../../domain/calculator.dart';

class ConverterState extends Equatable {
  const ConverterState({this.input = '100', this.base = 'USD'});

  /// Raw keypad expression.
  final String input;
  final String base;

  /// Value of the expression; zero while it cannot be evaluated.
  double get amount {
    final value = evaluate(input) ?? 0;
    return value < 0 ? 0 : value;
  }

  bool get isExpression => input.contains(RegExp('[+×÷-]'));

  ConverterState copyWith({String? input, String? base}) =>
      ConverterState(input: input ?? this.input, base: base ?? this.base);

  @override
  List<Object?> get props => [input, base];
}

/// Keypad and base currency, remembered between launches.
class ConverterCubit extends Cubit<ConverterState> {
  ConverterCubit(this._services)
    : super(
        ConverterState(
          input: _services.preferences.getString(_inputKey(_services)) ?? '100',
          base: _services.preferences.getString(_baseKey(_services)) ?? 'USD',
        ),
      );

  final AppServices _services;

  static String _inputKey(AppServices s) => '${s.namespace}.input';
  static String _baseKey(AppServices s) => '${s.namespace}.base';

  void press(String key) =>
      _set(state.copyWith(input: pressKey(state.input, key)));

  void clear() => _set(state.copyWith(input: '0'));

  void selectBase(String code) => _set(state.copyWith(base: code));

  /// Shows [amount] of [base] on the converter.
  void show(double amount, String base) => _set(
    ConverterState(
      input: amount == amount.roundToDouble()
          ? amount.toStringAsFixed(0)
          : amount.toStringAsFixed(2),
      base: base,
    ),
  );

  void _set(ConverterState next) {
    emit(next);
    _services.preferences
      ..setString(_inputKey(_services), next.input)
      ..setString(_baseKey(_services), next.base);
  }
}
