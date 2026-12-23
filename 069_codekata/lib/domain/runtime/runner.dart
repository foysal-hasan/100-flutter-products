import 'package:codekata/core/core.dart';

import '../challenge.dart';
import 'builtins.dart';
import 'lexer.dart';
import 'program.dart';
import 'scope.dart';
import 'values.dart';

/// Output of a free run.
class RunOutput extends Equatable {
  const RunOutput({required this.console, this.error});

  final List<String> console;
  final JsError? error;

  @override
  List<Object?> get props => [console, error?.message, error?.line];
}

/// Outcome of one test case.
class CaseResult extends Equatable {
  const CaseResult({
    required this.test,
    required this.passed,
    this.actual,
    this.error,
  });

  final TestCase test;
  final bool passed;

  /// Readable returned value; null when the code failed.
  final String? actual;
  final String? error;

  @override
  List<Object?> get props => [test, passed, actual, error];
}

class TestReport extends Equatable {
  const TestReport({
    this.cases = const [],
    this.console = const [],
    this.error,
    this.errorLine,
  });

  final List<CaseResult> cases;
  final List<String> console;

  /// Set when the code did not even start.
  final String? error;
  final int? errorLine;

  int get passed => cases.where((c) => c.passed).length;
  bool get isSolved =>
      error == null && cases.isNotEmpty && passed == cases.length;

  @override
  List<Object?> get props => [cases, console, error, errorLine];
}

Scope _start(Runtime runtime, String code) {
  final globals = Scope(runtime);
  declareGlobals(globals);
  final scope = globals.child(isFunction: true);
  ProgramParser(scan(code)).parseProgram()(scope);
  return scope;
}

/// Runs [code] and collects what it prints.
RunOutput runCode(String code) {
  final runtime = Runtime();
  try {
    _start(runtime, code);
    return RunOutput(console: runtime.console);
  } on JsError catch (e) {
    return RunOutput(console: runtime.console, error: e);
  }
}

/// Loads [code] fresh for every test, so that tests cannot influence each
/// other, and calls the function the challenge asks for.
TestReport runTests(String code, Challenge challenge) {
  final cases = <CaseResult>[];
  var console = const <String>[];
  for (final test in challenge.tests) {
    final runtime = Runtime();
    try {
      final Scope scope;
      try {
        scope = _start(runtime, code);
      } on JsError catch (e) {
        return TestReport(
          error: '$e',
          errorLine: e.line,
          console: runtime.console,
        );
      }
      final function = scope.has(challenge.functionName)
          ? scope.read(challenge.functionName)
          : null;
      if (function is! JsFunction) {
        return TestReport(
          error: 'Define a function called ${challenge.functionName}',
        );
      }
      final value = runtime.invoke(function, [
        for (final a in test.arguments) fromJsonValue(a),
      ]);
      cases.add(
        CaseResult(
          test: test,
          passed: deepEquals(value, fromJsonValue(test.expected)),
          actual: inspect(value),
        ),
      );
    } on JsError catch (e) {
      cases.add(
        CaseResult(test: test, passed: false, error: '$e (line ${e.line})'),
      );
    }
    if (runtime.console.isNotEmpty && console.isEmpty) {
      console = runtime.console;
    }
  }
  return TestReport(cases: cases, console: console);
}
