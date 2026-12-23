import 'builtins.dart';
import 'expressions.dart';
import 'lexer.dart';
import 'parser_base.dart';
import 'scope.dart';
import 'values.dart';

/// How a statement ended, when not normally.
sealed class Signal {
  const Signal();
}

class Break extends Signal {
  const Break();
}

class Continue extends Signal {
  const Continue();
}

class Return extends Signal {
  const Return(this.value);
  final Object? value;
}

typedef Exec = Signal? Function(Scope scope);

/// Loops, `try` and `switch`.
abstract class ControlFlowParser extends ExpressionParser {
  ControlFlowParser(super.tokens);

  Exec parseStatement();
  Exec parseStatements(bool Function() isDone);

  /// Parses up to the closing brace; the opening one is already read.
  Exec parseBlock();
  Exec parseDeclaration();

  /// Parses a value in parentheses.
  Eval parseCondition();

  Signal? loop(
    Scope s,
    bool Function() test,
    Signal? Function() body, [
    void Function()? step,
  ]) {
    while (test()) {
      s.runtime.tick();
      switch (body()) {
        case Break():
          return null;
        case final Return r:
          return r;
        case Continue() || null:
          step?.call();
      }
    }
    return null;
  }

  Exec parseFor() {
    advance();
    expect('(');
    final isDeclaration =
        current.isKeyword('let') ||
        current.isKeyword('const') ||
        current.isKeyword('var');
    if (isDeclaration) {
      final start = position;
      final isConst = advance().text == 'const';
      final bind = parsePattern();
      final isOf = current.type == TokenType.name && current.text == 'of';
      if (isOf || current.isKeyword('in')) {
        advance();
        final source = parseExpression().eval;
        expect(')');
        final body = parseStatement();
        return (s) {
          final value = source(s);
          final items = isOf
              ? iterate(s.runtime, value)
              : keysOf(value).cast<Object?>();
          var i = 0;
          return loop(s, () => i < items.length, () {
            final inner = s.child();
            bind(
              inner,
              items[i++],
              (name, v) => inner.declare(name, v, isConst: isConst),
            );
            return body(inner);
          });
        };
      }
      position = start;
    }
    final Exec? before = current.isSymbol(';')
        ? null
        : isDeclaration
        ? parseDeclaration()
        : (() {
            final e = parseExpression().eval;
            return (Scope s) {
              e(s);
              return null;
            };
          })();
    expect(';');
    final test = current.isSymbol(';') ? null : parseExpression().eval;
    expect(';');
    final step = current.isSymbol(')') ? null : parseExpression().eval;
    expect(')');
    final body = parseStatement();
    return (outer) {
      final s = outer.child();
      before?.call(s);
      return loop(
        s,
        () => test == null || truthy(test(s)),
        () => body(s),
        step == null ? null : () => step(s),
      );
    };
  }

  Exec parseTry() {
    advance();
    expect('{');
    final body = parseBlock();
    Binder? bind;
    Exec? handler;
    Exec? last;
    if (current.isKeyword('catch')) {
      advance();
      if (accept('(')) {
        bind = parsePattern();
        expect(')');
      }
      expect('{');
      handler = parseBlock();
    }
    if (current.isKeyword('finally')) {
      advance();
      expect('{');
      last = parseBlock();
    }
    if (handler == null && last == null) throw unexpected();
    return (s) {
      final depth = s.runtime.depth;
      try {
        return body(s);
      } on JsError catch (e) {
        if (handler == null || s.runtime.steps > s.runtime.maxSteps) rethrow;
        s.runtime.depth = depth;
        final scope = s.child();
        bind?.call(
          scope,
          e.value ?? <String, Object?>{'name': e.name, 'message': e.message},
          scope.declare,
        );
        return handler(scope);
      } finally {
        last?.call(s);
      }
    };
  }

  Exec parseSwitch() {
    advance();
    final value = parseCondition();
    expect('{');
    final cases = <(Eval?, Exec)>[];
    while (!accept('}')) {
      final token = advance();
      Eval? test;
      if (token.isKeyword('case')) {
        test = parseExpression().eval;
      } else if (!token.isKeyword('default')) {
        throw JsError.syntax('Unexpected "${token.text}"', token.line);
      }
      expect(':');
      cases.add((
        test,
        parseStatements(
          () =>
              current.isKeyword('case') ||
              current.isKeyword('default') ||
              current.isSymbol('}'),
        ),
      ));
    }
    return (outer) {
      final s = outer.child();
      final v = value(s);
      var from = cases.indexWhere(
        (c) => c.$1 != null && strictEquals(c.$1!(s), v),
      );
      if (from < 0) from = cases.indexWhere((c) => c.$1 == null);
      if (from < 0) return null;
      for (final (_, body) in cases.skip(from)) {
        final signal = body(s);
        if (signal is Break) return null;
        if (signal != null) return signal;
      }
      return null;
    };
  }
}
