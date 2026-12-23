import 'builtins.dart';
import 'functions.dart';
import 'lexer.dart';
import 'parser_base.dart';
import 'scope.dart';
import 'values.dart';

/// Numbers, strings, templates, arrays, objects and names.
abstract class LiteralParser extends FunctionParser {
  LiteralParser(super.tokens);

  /// Each argument appends its value, or all values of a spread.
  List<Object? Function(Scope, List<Object?>)> parseArguments() {
    expect('(');
    return parseItems(')');
  }

  List<Object? Function(Scope, List<Object?>)> parseItems(String close) {
    final items = <Object? Function(Scope, List<Object?>)>[];
    while (!accept(close)) {
      if (accept('...')) {
        final value = parseAssignment().eval;
        items.add((s, out) {
          out.addAll(iterate(s.runtime, value(s)));
          return null;
        });
      } else {
        final value = parseAssignment().eval;
        items.add((s, out) {
          out.add(value(s));
          return null;
        });
      }
      if (!current.isSymbol(close)) expect(',');
    }
    return items;
  }

  Expr parsePrimary() {
    final token = current;
    switch (token.type) {
      case TokenType.number:
        advance();
        final value = token.text.startsWith(RegExp('0[xX]'))
            ? int.parse(token.text).toDouble()
            : double.parse(
                token.text.endsWith('.') ? '${token.text}0' : token.text,
              );
        return Expr((_) => value);
      case TokenType.string:
        advance();
        return Expr((_) => token.text);
      case TokenType.template:
        return _parseTemplate(advance());
      case TokenType.name:
        advance();
        return Expr(
          (s) {
            s.runtime.line = token.line;
            return s.read(token.text);
          },
          name: token.text,
          reference: (s) => (
            get: () => s.read(token.text),
            set: (v) => s.write(token.text, v),
          ),
        );
      case TokenType.keyword:
        return _parseKeyword(token);
      case TokenType.symbol:
        if (accept('(')) {
          final inner = parseExpression();
          expect(')');
          return inner;
        }
        if (accept('[')) return _parseArray();
        if (accept('{')) return _parseObject();
        throw unexpected();
      case TokenType.end:
        throw unexpected();
    }
  }

  Expr _parseKeyword(SourceToken token) {
    advance();
    switch (token.text) {
      case 'true':
        return Expr((_) => true);
      case 'false':
        return Expr((_) => false);
      case 'null':
        return Expr((_) => null);
      case 'undefined':
        return Expr((_) => undefined);
      case 'this':
        return Expr((s) => s.has('this') ? s.read('this') : undefined);
      case 'function':
        return Expr(parseFunction());
      case 'new':
        final name = expectName();
        final args = current.isSymbol('(')
            ? parseArguments()
            : const <Object? Function(Scope, List<Object?>)>[];
        return Expr((s) {
          final type = s.read(name);
          final values = <Object?>[];
          for (final a in args) {
            a(s, values);
          }
          s.runtime.line = token.line;
          if (type is! JsFunction || type.construct == null) {
            throw s.runtime.fail('TypeError', '$name is not a constructor');
          }
          return type.construct!(values);
        });
      case 'class' || 'async' || 'await' || 'yield' || 'import' || 'export':
        throw JsError.syntax(
          '"${token.text}" is not available in CodeKata',
          token.line,
        );
      default:
        throw JsError.syntax('Unexpected "${token.text}"', token.line);
    }
  }

  Expr _parseTemplate(SourceToken token) {
    final pieces = <Eval>[];
    for (final (i, part) in token.parts.indexed) {
      if (i.isEven) {
        pieces.add((_) => part);
      } else {
        final inner = fork(scan(part, firstLine: token.line));
        final value = inner.parseExpression().eval;
        if (inner.current.type != TokenType.end) throw inner.unexpected();
        pieces.add(value);
      }
    }
    return Expr((s) => pieces.map((p) => display(p(s))).join());
  }

  Expr _parseArray() {
    final start = position;
    final items = parseItems(']');
    final end = position;
    Object? eval(Scope s) {
      final out = <Object?>[];
      for (final item in items) {
        item(s, out);
      }
      return out;
    }

    if (!current.isSymbol('=')) return Expr(eval);
    // Array on the left of an assignment, as in `[a, b] = [b, a]`.
    position = start;
    final targets = <Expr>[];
    while (!accept(']')) {
      targets.add(parseAssignment());
      if (!current.isSymbol(']')) expect(',');
    }
    position = end;
    if (targets.any((t) => t.reference == null)) return Expr(eval);
    return Expr(
      eval,
      reference: (s) => (
        get: () => eval(s),
        set: (v) {
          final values = iterate(s.runtime, v);
          for (final (i, t) in targets.indexed) {
            t.reference!(s).set(i < values.length ? values[i] : undefined);
          }
        },
      ),
    );
  }

  Expr _parseObject() {
    final fields = <void Function(Scope, Map<String, Object?>)>[];
    while (!accept('}')) {
      if (accept('...')) {
        final value = parseAssignment().eval;
        fields.add((s, out) {
          if (value(s) case final Map<String, Object?> m) out.addAll(m);
        });
      } else {
        final token = advance();
        Eval key = (_) => token.text;
        if (token.isSymbol('[')) {
          key = parseAssignment().eval;
          expect(']');
        } else if (token.type == TokenType.number) {
          key = (_) => double.parse(token.text);
        } else if (token.type == TokenType.symbol) {
          throw JsError.syntax('Unexpected "${token.text}"', token.line);
        }
        final Eval value;
        if (current.isSymbol('(')) {
          value = parseFunction(name: token.text);
        } else if (accept(':')) {
          value = parseAssignment().eval;
        } else {
          value = (s) => s.read(token.text);
        }
        fields.add((s, out) => out[display(key(s))] = value(s));
      }
      if (!current.isSymbol('}')) expect(',');
    }
    return Expr((s) {
      final out = <String, Object?>{};
      for (final f in fields) {
        f(s, out);
      }
      return out;
    });
  }
}
