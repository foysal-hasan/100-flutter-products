import 'builtins.dart';
import 'lexer.dart';
import 'literals.dart';
import 'parser_base.dart';
import 'scope.dart';
import 'values.dart';

const _precedence = {
  '??': 1, '||': 1, '&&': 2, '|': 3, '^': 4, '&': 5, //
  '==': 6, '!=': 6, '===': 6, '!==': 6,
  '<': 7, '>': 7, '<=': 7, '>=': 7, 'in': 7, 'instanceof': 7,
  '<<': 8, '>>': 8, '>>>': 8, '+': 9, '-': 9, '*': 10, '/': 10, '%': 10,
  '**': 11,
};

/// Operators, assignments, member access and calls.
abstract class ExpressionParser extends LiteralParser {
  ExpressionParser(super.tokens);

  @override
  Expr parseExpression() {
    var left = parseAssignment();
    while (accept(',')) {
      final first = left, second = parseAssignment();
      left = Expr((s) {
        first.eval(s);
        return second.eval(s);
      });
    }
    return left;
  }

  @override
  Expr parseAssignment() {
    if (isArrow()) return Expr(parseArrow());
    final target = _parseConditional();
    final token = current;
    if (token.type != TokenType.symbol ||
        !token.text.endsWith('=') ||
        _precedence.containsKey(token.text)) {
      return target;
    }
    final reference = target.reference;
    if (reference == null) {
      throw JsError.syntax('Only variables can be assigned', token.line);
    }
    advance();
    final value = parseAssignment();
    final operator = token.text.substring(0, token.text.length - 1);
    return Expr((s) {
      final r = reference(s);
      if (operator == '&&' || operator == '||' || operator == '??') {
        final old = r.get();
        final skip = switch (operator) {
          '&&' => !truthy(old),
          '||' => truthy(old),
          _ => old != null && old != undefined,
        };
        if (skip) return old;
      }
      final next =
          operator.isEmpty || const {'&&', '||', '??'}.contains(operator)
          ? value.eval(s)
          : binary(s.runtime, operator, r.get(), value.eval(s));
      s.runtime.line = token.line;
      r.set(next);
      return next;
    });
  }

  Expr _parseConditional() {
    final test = _parseBinary(1);
    if (!accept('?')) return test;
    final yes = parseAssignment();
    expect(':');
    final no = parseAssignment();
    return Expr((s) => truthy(test.eval(s)) ? yes.eval(s) : no.eval(s));
  }

  Expr _parseBinary(int minimum) {
    var left = _parseUnary();
    while (true) {
      final token = current;
      final isOperator =
          token.type == TokenType.symbol || token.type == TokenType.keyword;
      final level = isOperator ? _precedence[token.text] ?? 0 : 0;
      if (level < minimum) return left;
      advance();
      final right = _parseBinary(token.text == '**' ? level : level + 1);
      final a = left.eval, b = right.eval;
      final op = token.text;
      left = Expr(switch (op) {
        '&&' => (s) {
          final v = a(s);
          return truthy(v) ? b(s) : v;
        },
        '||' => (s) {
          final v = a(s);
          return truthy(v) ? v : b(s);
        },
        '??' => (s) {
          final v = a(s);
          return v == null || v == undefined ? b(s) : v;
        },
        _ => (s) => binary(s.runtime, op, a(s), b(s)),
      });
    }
  }

  Expr _parseUnary() {
    final token = current;
    if (token.type == TokenType.symbol) {
      switch (token.text) {
        case '!' || '-' || '+' || '~':
          advance();
          final value = _parseUnary().eval;
          return Expr(switch (token.text) {
            '!' => (s) => !truthy(value(s)),
            '-' => (s) => -toNumber(value(s)),
            '+' => (s) => toNumber(value(s)),
            _ => (s) => (~toInt32(value(s))).toDouble(),
          });
        case '++' || '--':
          advance();
          return _step(_parseUnary(), token, returnsOld: false);
      }
    }
    if (token.isKeyword('typeof')) {
      advance();
      final value = _parseUnary();
      return Expr(
        (s) => value.name != null && !s.has(value.name!)
            ? 'undefined'
            : typeName(value.eval(s)),
      );
    }
    if (token.isKeyword('delete')) {
      advance();
      final value = _parseUnary().reference;
      if (value == null) throw unexpected();
      return Expr((s) {
        value(s).set(deleted);
        return true;
      });
    }
    final value = _parsePostfix();
    if ((current.isSymbol('++') || current.isSymbol('--')) &&
        !current.breakBefore) {
      return _step(value, advance(), returnsOld: true);
    }
    return value;
  }

  Expr _step(Expr target, SourceToken token, {required bool returnsOld}) {
    final reference = target.reference;
    if (reference == null) {
      throw JsError.syntax('Only variables can be changed', token.line);
    }
    final by = token.text == '++' ? 1 : -1;
    return Expr((s) {
      final r = reference(s);
      final old = toNumber(r.get());
      r.set(old + by);
      return returnsOld ? old : old + by;
    });
  }

  Expr _parsePostfix() {
    var target = parsePrimary();
    while (true) {
      final token = current;
      if (accept('.')) {
        target = _member(target, _propertyName(), token.line, false);
      } else if (accept('?.')) {
        if (current.isSymbol('(') || current.isSymbol('[')) {
          throw JsError.syntax('Use ?. only before a name', token.line);
        }
        target = _member(target, _propertyName(), token.line, true);
      } else if (accept('[')) {
        final key = parseExpression().eval;
        expect(']');
        target = _member(target, key, token.line, false);
      } else if (token.isSymbol('(')) {
        target = _call(target, parseArguments(), token.line);
      } else {
        return target;
      }
    }
  }

  Eval _propertyName() {
    final token = advance();
    if (token.type != TokenType.name && token.type != TokenType.keyword) {
      throw JsError.syntax('Expected a property name', token.line);
    }
    return (_) => token.text;
  }

  Expr _member(Expr object, Eval key, int line, bool optional) {
    Reference reference(Scope s) {
      final target = object.eval(s);
      final name = key(s);
      s.runtime.line = line;
      return (
        get: () => optional && (target == null || target == undefined)
            ? undefined
            : readMember(s.runtime, target, name),
        set: (v) => writeMember(s.runtime, target, name, v),
      );
    }

    return MemberExpr(
      object.eval,
      key,
      optional,
      (s) => reference(s).get(),
      reference,
    );
  }

  Expr _call(
    Expr callee,
    List<Object? Function(Scope, List<Object?>)> args,
    int line,
  ) => Expr((s) {
    Object? self = undefined;
    Object? function;
    var label = callee.name ?? 'This value';
    if (callee is MemberExpr) {
      self = callee.object(s);
      if (callee.optional && (self == null || self == undefined)) {
        return undefined;
      }
      final key = callee.key(s);
      s.runtime.line = line;
      function = readMember(s.runtime, self, key);
      label = display(key);
    } else {
      function = callee.eval(s);
    }
    final values = <Object?>[];
    for (final a in args) {
      a(s, values);
    }
    s.runtime.line = line;
    if (function is! JsFunction) {
      throw s.runtime.fail('TypeError', '$label is not a function');
    }
    return s.runtime.invoke(function, values, self);
  });
}
