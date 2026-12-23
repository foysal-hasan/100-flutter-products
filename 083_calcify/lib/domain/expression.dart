import 'dart:math' as math;

/// Function names understood by [evaluate].
const functionNames = {
  'sin',
  'cos',
  'tan',
  'asin',
  'acos',
  'atan',
  'ln',
  'log',
  'exp',
  'abs',
  'sqrt',
  'round',
  'floor',
  'ceil',
};

/// Evaluates [source], looking up names in [variables]. Throws a
/// [FormatException] with a user-readable message when the expression is
/// invalid or has no finite result.
double evaluate(
  String source, {
  bool degrees = true,
  Map<String, double> variables = const {},
}) {
  final value = _Parser(source.replaceAll(' ', ''), degrees, variables).parse();
  if (!value.isFinite) throw const FormatException('Result is undefined');
  return value;
}

/// Trims floating-point noise and trailing zeros.
String formatResult(double value) {
  if (value == 0) return '0';
  final magnitude = value.abs();
  if (magnitude >= 1e15 || magnitude < 1e-9) {
    return value
        .toStringAsExponential(8)
        .replaceFirst(RegExp(r'\.?0+e'), 'e')
        .replaceFirst('e+', 'e');
  }
  var text = value.toStringAsPrecision(13);
  if (text.contains('e')) text = value.toStringAsFixed(0);
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

/// Names used in [source] that are neither functions nor constants, in order of
/// appearance.
List<String> variablesIn(String source) => {
  // "2e3" is a number, so exponents are removed first.
  for (final match in RegExp(
    '[a-z]+',
  ).allMatches(source.replaceAll(RegExp(r'\d\.?\d*e[+-]?\d+'), '0')))
    if (!functionNames.contains(match[0]) && match[0] != 'e') match[0]!,
}.toList();

/// Returns why [name] cannot be a variable, or null.
String? variableNameError(String name, Iterable<String> taken) {
  if (!RegExp(r'^[a-z]{1,12}$').hasMatch(name)) {
    return 'Use 1 to 12 small letters';
  }
  if (functionNames.contains(name) ||
      const {'e', 'x', 'ans', 'total', 'prev'}.contains(name)) {
    return '"$name" is reserved';
  }
  return taken.contains(name) ? 'You already use this name' : null;
}

/// Recursive-descent parser. Precedence, loosest first: sum, product, sign,
/// power (right associative), postfix.
class _Parser {
  _Parser(this._source, this._degrees, this._variables);

  static final _number = RegExp(r'(\d+\.?\d*|\.\d+)(e[+-]?\d+)?');
  static final _word = RegExp('[a-z]+');

  final String _source;
  final bool _degrees;
  final Map<String, double> _variables;
  int _position = 0;
  bool _isPercent = false;

  double parse() {
    if (_source.isEmpty) throw const FormatException('Enter an expression');
    final value = _sum();
    if (_position < _source.length) {
      throw const FormatException('Check the expression');
    }
    return value;
  }

  bool _take(String symbol) {
    if (!_source.startsWith(symbol, _position)) return false;
    _position += symbol.length;
    return true;
  }

  double _sum() {
    var left = _product();
    while (true) {
      final sign = _take('+') ? 1 : (_take('−') || _take('-') ? -1 : 0);
      if (sign == 0) return left;
      final right = _product();
      left += sign * (_isPercent ? left * right : right);
      _isPercent = false;
    }
  }

  double _product() {
    var left = _signed();
    while (true) {
      if (_take('×') || _take('*')) {
        left *= _signed();
      } else if (_take('÷') || _take('/')) {
        final divisor = _signed();
        if (divisor == 0) throw const FormatException('Cannot divide by zero');
        left /= divisor;
      } else if (_startsOperand) {
        left *= _power();
      } else {
        return left;
      }
      _isPercent = false;
    }
  }

  bool get _startsOperand =>
      _position < _source.length &&
      RegExp(r'[\d.(a-zπ√]').hasMatch(_source[_position]);

  double _signed() {
    if (_take('−') || _take('-')) return -_signed();
    if (_take('+')) return _signed();
    return _power();
  }

  double _power() {
    final base = _postfix();
    if (!_take('^')) return base;
    final exponent = _signed();
    _isPercent = false;
    return math.pow(base, exponent).toDouble();
  }

  double _postfix() {
    var value = _operand();
    _isPercent = false;
    while (true) {
      if (_take('%')) {
        value /= 100;
        _isPercent = true;
      } else if (_take('!')) {
        value = _factorial(value);
        _isPercent = false;
      } else {
        return value;
      }
    }
  }

  double _operand() {
    if (_take('(')) {
      final value = _sum();
      // A missing closing bracket at the end is accepted, as on most calculators.
      if (!_take(')') && _position < _source.length) {
        throw const FormatException('Missing a closing bracket');
      }
      return value;
    }
    if (_take('π')) return math.pi;
    if (_take('√')) return _root(_postfix());
    final number = _number.matchAsPrefix(_source, _position);
    if (number != null) {
      _position = number.end;
      return double.parse(number[0]!);
    }
    final word = _word.matchAsPrefix(_source, _position)?[0];
    if (word == null) throw const FormatException('Incomplete expression');
    _position += word.length;
    if (word == 'e') return math.e;
    if (!functionNames.contains(word)) {
      return _variables[word] ??
          (throw FormatException('Unknown name "$word"'));
    }
    if (_position >= _source.length || _source[_position] != '(') {
      throw const FormatException('Function needs brackets');
    }
    return _call(word, _operand());
  }

  double _call(String name, double x) {
    final radians = _degrees ? x * math.pi / 180 : x;
    final perRadian = _degrees ? 180 / math.pi : 1.0;
    return switch (name) {
      'sin' => _snap(math.sin(radians)),
      'cos' => _snap(math.cos(radians)),
      'tan' when _snap(math.cos(radians)) == 0 => throw const FormatException(
        'Result is undefined',
      ),
      'tan' => _snap(math.tan(radians)),
      'asin' => math.asin(x) * perRadian,
      'acos' => math.acos(x) * perRadian,
      'atan' => math.atan(x) * perRadian,
      'ln' => math.log(x),
      'exp' => math.exp(x),
      'abs' => x.abs(),
      'sqrt' => _root(x),
      'round' => x.roundToDouble(),
      'floor' => x.floorToDouble(),
      'ceil' => x.ceilToDouble(),
      'log' => _snapInteger(math.log(x) / math.ln10),
      _ => throw FormatException('Unknown function $name'),
    };
  }

  double _snap(double value) => value.abs() < 1e-15 ? 0 : value;

  double _snapInteger(double value) {
    if (!value.isFinite) return value;
    final nearest = value.roundToDouble();
    return (value - nearest).abs() < 1e-14 ? nearest : value;
  }

  double _root(double x) => x < 0
      ? throw const FormatException('Root of a negative number')
      : math.sqrt(x);

  double _factorial(double value) {
    if (value < 0 || value != value.roundToDouble() || value > 170) {
      throw const FormatException('Factorial needs a whole number up to 170');
    }
    var product = 1.0;
    for (var i = 2; i <= value; i++) {
      product *= i;
    }
    return product;
  }
}
