import 'control_flow.dart';
import 'lexer.dart';
import 'parser_base.dart';
import 'scope.dart';
import 'values.dart';

/// Compiles statements. The result runs against a [Scope].
class ProgramParser extends ControlFlowParser {
  ProgramParser(super.tokens);

  @override
  ParserBase fork(List<SourceToken> tokens) => ProgramParser(tokens);

  /// Compiles the whole source.
  void Function(Scope) parseProgram() {
    final body = parseStatements(() => current.type == TokenType.end);
    return (s) => body(s);
  }

  @override
  Eval parseFunctionBody() {
    expect('{');
    final body = parseStatements(() => accept('}'));
    return (s) => switch (body(s)) {
      Return(:final value) => value,
      _ => undefined,
    };
  }

  /// Function declarations run first, so they can be used before their line.
  @override
  Exec parseStatements(bool Function() isDone) {
    final functions = <(String, Eval)>[];
    final statements = <Exec>[];
    while (!isDone()) {
      if (current.type == TokenType.end) throw unexpected();
      if (current.isKeyword('function') && peek().type == TokenType.name) {
        advance();
        functions.add((current.text, parseFunction()));
      } else {
        statements.add(parseStatement());
      }
    }
    return (s) {
      for (final (name, function) in functions) {
        s.declare(name, function(s));
      }
      for (final statement in statements) {
        final signal = statement(s);
        if (signal != null) return signal;
      }
      return null;
    };
  }

  /// Ends at a semicolon, a closing brace or a line break.
  void _endStatement() {
    if (accept(';') ||
        current.isSymbol('}') ||
        current.breakBefore ||
        current.type == TokenType.end) {
      return;
    }
    throw unexpected();
  }

  @override
  Exec parseStatement() {
    final token = current;
    if (accept(';')) return (_) => null;
    if (accept('{')) return parseBlock();
    if (token.type == TokenType.keyword) {
      final statement = _parseKeywordStatement(token);
      if (statement != null) return statement;
    }
    final value = parseExpression().eval;
    _endStatement();
    return (s) {
      s.runtime
        ..line = token.line
        ..tick();
      value(s);
      return null;
    };
  }

  @override
  Exec parseBlock() {
    final body = parseStatements(() => accept('}'));
    return (s) => body(s.child());
  }

  Exec? _parseKeywordStatement(SourceToken token) {
    switch (token.text) {
      case 'let' || 'const' || 'var':
        final declaration = parseDeclaration();
        _endStatement();
        return declaration;
      case 'if':
        advance();
        final test = parseCondition();
        final yes = parseStatement();
        final no = current.isKeyword('else')
            ? (() {
                advance();
                return parseStatement();
              })()
            : null;
        return (s) {
          s.runtime.line = token.line;
          return truthy(test(s)) ? yes(s) : no?.call(s);
        };
      case 'while':
        advance();
        final test = parseCondition();
        final body = parseStatement();
        return (s) => loop(s, () => truthy(test(s)), () => body(s));
      case 'do':
        advance();
        final body = parseStatement();
        if (!current.isKeyword('while')) throw unexpected();
        advance();
        final test = parseCondition();
        accept(';');
        return (s) {
          var first = true;
          return loop(s, () {
            final go = first || truthy(test(s));
            first = false;
            return go;
          }, () => body(s));
        };
      case 'for':
        return parseFor();
      case 'return':
        advance();
        if (current.breakBefore ||
            current.isSymbol(';') ||
            current.isSymbol('}') ||
            current.type == TokenType.end) {
          accept(';');
          return (_) => const Return(undefined);
        }
        final value = parseExpression().eval;
        _endStatement();
        return (s) {
          s.runtime
            ..line = token.line
            ..tick();
          return Return(value(s));
        };
      case 'break':
        advance();
        _endStatement();
        return (_) => const Break();
      case 'continue':
        advance();
        _endStatement();
        return (_) => const Continue();
      case 'throw':
        advance();
        final value = parseExpression().eval;
        _endStatement();
        return (s) {
          final thrown = value(s);
          final fields = thrown is Map<String, Object?> ? thrown : null;
          throw JsError(
            display(fields?['name'] ?? 'Error'),
            fields == null ? display(thrown) : display(fields['message']),
            token.line,
            value: thrown,
          );
        };
      case 'try':
        return parseTry();
      case 'switch':
        return parseSwitch();
      default:
        return null;
    }
  }

  @override
  Eval parseCondition() {
    expect('(');
    final test = parseExpression().eval;
    expect(')');
    return test;
  }

  @override
  Exec parseDeclaration() {
    final kind = advance().text;
    final parts = <(Binder, Eval?, int)>[];
    do {
      final line = current.line;
      final bind = parsePattern();
      final value = accept('=') ? parseAssignment().eval : null;
      if (value == null && kind == 'const') {
        throw JsError.syntax('A const needs a value', line);
      }
      parts.add((bind, value, line));
    } while (accept(','));
    return (s) {
      for (final (bind, value, line) in parts) {
        s.runtime
          ..line = line
          ..tick();
        bind(s, value == null ? undefined : value(s), (name, v) {
          if (kind == 'var') return s.declareVar(name, v);
          if (s.declares(name)) {
            s.runtime.line = line;
            throw s.runtime.fail('SyntaxError', '$name is already declared');
          }
          s.declare(name, v, isConst: kind == 'const');
        });
      }
      return null;
    };
  }
}
