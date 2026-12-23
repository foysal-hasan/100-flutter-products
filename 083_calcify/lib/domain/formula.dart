import 'package:calcify/core/core.dart';

import 'expression.dart';

enum FormulaCategory {
  health('Health'),
  geometry('Geometry'),
  physics('Physics'),
  money('Money'),
  home('Home'),
  mine('Mine');

  const FormulaCategory(this.label);

  final String label;
}

/// One value the user fills in.
class FormulaInput extends Equatable {
  const FormulaInput(this.name, this.label, [this.unit = '']);

  /// Name used in the expression.
  final String name;
  final String label;
  final String unit;

  @override
  List<Object?> get props => [name, label, unit];
}

class Formula extends Entity {
  const Formula({
    required this.id,
    required this.name,
    required this.category,
    required this.expression,
    required this.inputs,
    this.unit = '',
    this.isFavourite = false,
  });

  @override
  final String id;
  final String name;
  final FormulaCategory category;
  final String expression;
  final List<FormulaInput> inputs;

  /// Unit of the result.
  final String unit;
  final bool isFavourite;

  bool get isCustom => category == FormulaCategory.mine;

  /// Null until every input has a value; throws [FormatException] when the
  /// values give no finite result.
  double? run(Map<String, double> values, {bool degrees = true}) {
    if (inputs.any((i) => !values.containsKey(i.name))) return null;
    return evaluate(expression, variables: values, degrees: degrees);
  }

  /// The expression with numbers in place of names, for the history.
  String substituted(Map<String, double> values) =>
      expression.replaceAllMapped(RegExp('[a-z]+'), (match) {
        final value = values[match[0]];
        if (value == null) return match[0]!;
        final text = formatResult(value).replaceFirst('-', '−');
        return '($text)';
      });

  Formula copyWith({bool? isFavourite}) => Formula(
    id: id,
    name: name,
    category: category,
    expression: expression,
    inputs: inputs,
    unit: unit,
    isFavourite: isFavourite ?? this.isFavourite,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    expression,
    inputs,
    unit,
    isFavourite,
  ];
}

/// Checks syntax by evaluating with sample values.
String? formulaError(String expression) {
  if (expression.trim().isEmpty) return 'Enter an expression';
  final names = variablesIn(expression);
  if (names.isEmpty) return 'Use at least one name, for example a×2';
  // Several samples avoid rejecting formulas that are undefined at one point.
  String? error;
  for (final sample in const [2.0, 0.5, 10.0]) {
    try {
      evaluate(
        expression,
        variables: {for (final (i, n) in names.indexed) n: sample + i},
      );
      return null;
    } on FormatException catch (e) {
      error = e.message;
    }
  }
  return error;
}
