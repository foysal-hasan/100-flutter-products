import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';

class CalculatorState extends Equatable {
  const CalculatorState({
    this.expression = '',
    this.error,
    this.answer,
    this.isAnswer = false,
  });

  final String expression;
  final String? error;

  /// Result of the last calculation, available as `ans`.
  final double? answer;

  /// Whether [expression] is the answer to the previous calculation.
  final bool isAnswer;

  /// Live result, or null while the expression is incomplete.
  String? preview({
    required bool degrees,
    required Map<String, double> variables,
  }) {
    if (expression.isEmpty || isAnswer) return null;
    try {
      return formatResult(
        evaluate(
          expression,
          degrees: degrees,
          variables: {...variables, 'ans': ?answer},
        ),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  List<Object?> get props => [expression, error, answer, isAnswer];
}

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(const CalculatorState());

  static const _maxLength = 80;
  static const _operators = ['+', '−', '×', '÷', '^'];
  static final _wordTail = RegExp(r'[a-z]+\(?$');
  static final _answerName = RegExp('(?<![a-z])ans(?![a-z])');

  void _set(String expression) =>
      emit(CalculatorState(expression: expression, answer: state.answer));

  void input(String token) {
    var current = state.expression;
    final isOperator = _operators.contains(token);
    final continues = isOperator || token == '%' || token == '!';
    if (state.isAnswer && !continues) current = '';
    if (current.length + token.length > _maxLength) return;

    if (isOperator) {
      if (current.isEmpty && token != '−') return;
      final last = current.isEmpty ? '' : current[current.length - 1];
      final startsNegative =
          token == '−' && const ['×', '÷', '^'].contains(last);
      if (!startsNegative) {
        while (current.isNotEmpty &&
            _operators.contains(current[current.length - 1])) {
          current = current.substring(0, current.length - 1);
        }
        if (current.isEmpty && token != '−') return;
      }
    }
    if (token == '.' && RegExp(r'\d*\.\d*$').hasMatch(current)) return;
    // Two names in a row would read as one, so they are multiplied.
    final joinsWords =
        RegExp(r'[a-z]$').hasMatch(current) && RegExp('^[a-z]').hasMatch(token);
    _set(joinsWords ? '$current×$token' : current + token);
  }

  void bracket() {
    final current = state.isAnswer ? '' : state.expression;
    final open =
        '('.allMatches(current).length - ')'.allMatches(current).length;
    final endsOperand = RegExp(r'[\da-z.)π%!]$').hasMatch(current);
    input(open > 0 && endsOperand ? ')' : '(');
  }

  void backspace() {
    final current = state.expression;
    if (current.isEmpty) return;
    final tail = _wordTail.firstMatch(current);
    _set(current.substring(0, tail?.start ?? current.length - 1));
  }

  void clear() => _set('');

  void load(String expression) => _set(expression);

  /// Evaluates and returns a record for the history, or null on error.
  Calculation? submit({
    required bool degrees,
    required Map<String, double> variables,
  }) {
    if (state.expression.isEmpty || state.isAnswer) return null;
    try {
      final value = evaluate(
        state.expression,
        degrees: degrees,
        variables: {...variables, 'ans': ?state.answer},
      );
      final result = formatResult(value);
      // `ans` changes later, so the record keeps its present value.
      final expression = state.expression.replaceAll(
        _answerName,
        '(${formatResult(state.answer ?? 0).replaceFirst('-', '−')})',
      );
      emit(
        CalculatorState(
          expression: result.replaceFirst('-', '−'),
          answer: value,
          isAnswer: true,
        ),
      );
      return Calculation(
        id: newId(),
        expression: expression,
        result: result,
        createdAt: DateTime.now(),
      );
    } on FormatException catch (error) {
      emit(
        CalculatorState(
          expression: state.expression,
          error: error.message,
          answer: state.answer,
        ),
      );
      return null;
    }
  }
}
