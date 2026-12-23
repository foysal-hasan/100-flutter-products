import 'builtins.dart';
import 'lexer.dart';
import 'parser_base.dart';
import 'scope.dart';
import 'values.dart';

/// Functions, arrows, parameters and destructuring patterns.
abstract class FunctionParser extends ParserBase {
  FunctionParser(super.tokens);

  bool isArrow() {
    if (current.type == TokenType.name) return peek().isSymbol('=>');
    if (!current.isSymbol('(')) return false;
    var depth = 0;
    for (var i = position; i < tokens.length; i++) {
      final t = tokens[i];
      if (t.isSymbol('(') || t.isSymbol('[') || t.isSymbol('{')) depth++;
      if (t.isSymbol(')') || t.isSymbol(']') || t.isSymbol('}')) depth--;
      if (depth == 0) {
        return i + 1 < tokens.length && tokens[i + 1].isSymbol('=>');
      }
    }
    return false;
  }

  Eval parseArrow() {
    final List<_Parameter> parameters;
    if (current.type == TokenType.name) {
      final name = advance().text;
      parameters = [_Parameter((s, v, bind) => bind(name, v))];
    } else {
      parameters = _parseParameters();
    }
    expect('=>');
    final body = current.isSymbol('{')
        ? parseFunctionBody()
        : parseAssignment().eval;
    return (s) => JsFunction('', _caller(s, parameters, body));
  }

  /// Parses from the parameter list, or from an optional name before it.
  Eval parseFunction({String name = ''}) {
    final own = current.type == TokenType.name ? advance().text : name;
    final parameters = _parseParameters();
    final body = parseFunctionBody();
    return (s) =>
        JsFunction(own, _caller(s, parameters, body, bindsThis: true));
  }

  Object? Function(List<Object?>, Object?) _caller(
    Scope outer,
    List<_Parameter> parameters,
    Eval body, {
    bool bindsThis = false,
  }) => (args, self) {
    final scope = outer.child(isFunction: true);
    if (bindsThis) scope.declare('this', self);
    for (final (i, p) in parameters.indexed) {
      var value = p.isRest
          ? <Object?>[...args.skip(i)]
          : i < args.length
          ? args[i]
          : undefined;
      if (value == undefined && p.fallback != null) value = p.fallback!(scope);
      p.bind(scope, value, scope.declare);
    }
    return body(scope);
  };

  List<_Parameter> _parseParameters() {
    expect('(');
    final list = <_Parameter>[];
    while (!accept(')')) {
      final isRest = accept('...');
      final bind = parsePattern();
      final fallback = accept('=') ? parseAssignment().eval : null;
      list.add(_Parameter(bind, fallback: fallback, isRest: isRest));
      if (!current.isSymbol(')')) expect(',');
    }
    return list;
  }

  /// A name, `[a, b]` or `{ a, b: c }` on the left of a declaration.
  Binder parsePattern() {
    if (accept('[')) {
      final parts = <(Binder, Eval?)>[];
      while (!accept(']')) {
        final bind = parsePattern();
        parts.add((bind, accept('=') ? parseAssignment().eval : null));
        if (!current.isSymbol(']')) expect(',');
      }
      return (s, v, bind) {
        final values = iterate(s.runtime, v);
        for (final (i, (part, fallback)) in parts.indexed) {
          var value = i < values.length ? values[i] : undefined;
          if (value == undefined && fallback != null) value = fallback(s);
          part(s, value, bind);
        }
      };
    }
    if (accept('{')) {
      final parts = <(String, Binder, Eval?)>[];
      while (!accept('}')) {
        final key = expectName();
        final Binder bind = accept(':')
            ? parsePattern()
            : (s, v, declare) => declare(key, v);
        parts.add((key, bind, accept('=') ? parseAssignment().eval : null));
        if (!current.isSymbol('}')) expect(',');
      }
      return (s, v, bind) {
        for (final (key, part, fallback) in parts) {
          var value = readMember(s.runtime, v, key);
          if (value == undefined && fallback != null) value = fallback(s);
          part(s, value, bind);
        }
      };
    }
    final name = expectName();
    return (s, v, bind) => bind(name, v);
  }
}

class _Parameter {
  const _Parameter(this.bind, {this.fallback, this.isRest = false});

  final Binder bind;
  final Eval? fallback;
  final bool isRest;
}
