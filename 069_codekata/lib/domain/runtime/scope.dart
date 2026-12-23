import 'values.dart';

class _Binding {
  _Binding(this.value, this.isConst);
  Object? value;
  final bool isConst;
}

/// Limits and output of one run.
class Runtime {
  Runtime({this.maxSteps = 1500000});

  final int maxSteps;
  final console = <String>[];
  int steps = 0;
  int depth = 0;

  /// Line being executed, for error messages.
  int line = 1;

  static const _maxDepth = 400;
  static const maxLength = 200000;

  /// Counts work so that endless loops stop.
  void tick() {
    if (++steps > maxSteps) {
      throw fail('Error', 'Stopped: this looks like an endless loop');
    }
  }

  void checkLength(int length) {
    if (length > maxLength) {
      throw fail('RangeError', 'This value is getting too large');
    }
  }

  Object? invoke(JsFunction f, List<Object?> args, [Object? self = undefined]) {
    tick();
    if (++depth > _maxDepth) {
      depth = 0;
      throw fail('RangeError', 'Too much recursion. Is there a base case?');
    }
    final result = f.call(args, self);
    depth--;
    return result;
  }

  JsError fail(String name, String message) => JsError(name, message, line);
}

class Scope {
  Scope(this.runtime, [this.parent, this.isFunction = true]);

  final Runtime runtime;
  final Scope? parent;

  /// Where `var` declarations land.
  final bool isFunction;
  final _bindings = <String, _Binding>{};

  Scope child({bool isFunction = false}) => Scope(runtime, this, isFunction);

  /// Declares a `var`. Repeating one without a value keeps the old value.
  void declareVar(String name, Object? value) {
    Scope s = this;
    while (!s.isFunction && s.parent != null) {
      s = s.parent!;
    }
    if (value == undefined && s.declares(name)) return;
    s.declare(name, value);
  }

  void declare(String name, Object? value, {bool isConst = false}) =>
      _bindings[name] = _Binding(value, isConst);

  bool declares(String name) => _bindings.containsKey(name);

  _Binding? _find(String name) {
    for (Scope? s = this; s != null; s = s.parent) {
      if (s._bindings[name] case final found?) return found;
    }
    return null;
  }

  bool has(String name) => _find(name) != null;

  Object? read(String name) {
    final binding = _find(name);
    if (binding == null) {
      throw runtime.fail('ReferenceError', '$name is not defined');
    }
    return binding.value;
  }

  void write(String name, Object? value) {
    final binding = _find(name);
    if (binding == null) {
      throw runtime.fail('ReferenceError', '$name is not defined');
    }
    if (binding.isConst) {
      throw runtime.fail('TypeError', 'Cannot reassign the constant $name');
    }
    binding.value = value;
  }
}
