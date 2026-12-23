/// Evaluates keypad expressions such as `12.5×3+4`. Multiplication and division
/// bind tighter; a trailing operator is ignored. Returns null for division by
/// zero or malformed input.
double? evaluate(String expression) {
  var text = expression;
  while (text.isNotEmpty && operators.contains(text[text.length - 1])) {
    text = text.substring(0, text.length - 1);
  }
  final numbers = <double>[];
  final pending = <String>[];
  var start = 0;
  for (var i = 0; i <= text.length; i++) {
    if (i < text.length && !operators.contains(text[i])) continue;
    final value = double.tryParse(text.substring(start, i));
    if (value == null) return null;
    if (pending.isNotEmpty && (pending.last == '×' || pending.last == '÷')) {
      final left = numbers.removeLast();
      if (pending.removeLast() == '×') {
        numbers.add(left * value);
      } else {
        if (value == 0) return null;
        numbers.add(left / value);
      }
    } else {
      numbers.add(value);
    }
    if (i < text.length) pending.add(text[i]);
    start = i + 1;
  }
  var total = numbers.first;
  for (var i = 0; i < pending.length; i++) {
    total += pending[i] == '+' ? numbers[i + 1] : -numbers[i + 1];
  }
  return total;
}

const operators = '+-×÷';
const backspace = '<';

/// Applies one keypad [key] to [input], or returns [input] when not allowed.
/// Each number has at most nine whole and two decimal digits.
String pressKey(String input, String key) {
  if (key == backspace) {
    return input.length <= 1 ? '0' : input.substring(0, input.length - 1);
  }
  final last = input[input.length - 1];
  if (operators.contains(key)) {
    if (input.length > 40) return input;
    return operators.contains(last)
        ? input.substring(0, input.length - 1) + key
        : '$input$key';
  }
  final cut = input.lastIndexOf(RegExp('[$_escaped]')) + 1;
  final number = input.substring(cut);
  final next = switch (key) {
    '.' => number.isEmpty ? '0.' : '$number.',
    _ => number == '0' ? key : '$number$key',
  };
  return _number.hasMatch(next) ? input.substring(0, cut) + next : input;
}

const _escaped = r'+\-×÷';
final _number = RegExp(r'^\d{1,9}(\.\d{0,2})?$');
