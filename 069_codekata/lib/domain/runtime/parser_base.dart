import 'dart:math' as math;

import 'lexer.dart';
import 'scope.dart';
import 'values.dart';

typedef Eval = Object? Function(Scope scope);

/// Something that can be read and assigned once its parts are evaluated.
typedef Reference = ({
  Object? Function() get,
  void Function(Object? value) set,
});

/// Binds a value to one or more names.
typedef Binder =
    void Function(Scope scope, Object? value, void Function(String, Object?));

/// A compiled expression. [reference] is null when it cannot be assigned.
class Expr {
  const Expr(this.eval, {this.reference, this.name});

  final Eval eval;
  final Reference Function(Scope scope)? reference;
  final String? name;
}

/// Access such as `list.length`, kept apart so that calls know their object.
class MemberExpr extends Expr {
  const MemberExpr(
    this.object,
    this.key,
    this.optional,
    super.eval,
    Reference Function(Scope) reference,
  ) : super(reference: reference);

  final Eval object;
  final Eval key;
  final bool optional;
}

/// Token cursor shared by all parser layers. Each layer adds one part of the
/// grammar and compiles it into closures.
abstract class ParserBase {
  ParserBase(this.tokens);

  final List<SourceToken> tokens;
  int position = 0;

  SourceToken get current => tokens[position];
  SourceToken peek([int ahead = 1]) =>
      tokens[math.min(position + ahead, tokens.length - 1)];
  SourceToken advance() =>
      tokens[position < tokens.length - 1 ? position++ : position];

  JsError unexpected() => JsError.syntax(
    current.type == TokenType.end
        ? 'The code ends too early. Is a bracket missing?'
        : 'Unexpected "${current.text}"',
    current.line,
  );

  bool accept(String symbol) {
    if (!current.isSymbol(symbol)) return false;
    advance();
    return true;
  }

  void expect(String symbol) {
    if (accept(symbol)) return;
    throw current.type == TokenType.end
        ? unexpected()
        : JsError.syntax(
            'Expected "$symbol" but found "${current.text}"',
            current.line,
          );
  }

  String expectName() {
    if (current.type != TokenType.name) throw unexpected();
    return advance().text;
  }

  /// Parses `{ ... }` as a function body and returns the returned value.
  Eval parseFunctionBody();

  /// Parses one value, without the comma operator.
  Expr parseAssignment();

  /// Parses values separated by commas.
  Expr parseExpression();

  /// A parser of the same kind for the code inside a template literal.
  ParserBase fork(List<SourceToken> tokens);
}
