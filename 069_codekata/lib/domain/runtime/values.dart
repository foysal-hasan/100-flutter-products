/// Values of the kata runtime: `double`, `String`, `bool`, `null`,
/// [undefined], `List` for arrays, `Map` for objects, [JsMap], [JsSet] and
/// [JsFunction].
library;

/// A problem in the learner's code, with the line it happened on.
class JsError implements Exception {
  const JsError(this.name, this.message, this.line, {this.value});

  const JsError.syntax(String message, int line)
    : this('SyntaxError', message, line);

  final String name;
  final String message;
  final int line;

  /// The value given to `throw`.
  final Object? value;

  @override
  String toString() => '$name: $message';
}

class Undefined {
  const Undefined._();
}

const undefined = Undefined._();

class JsFunction {
  JsFunction(this.name, this.call, {this.construct, this.properties});

  final String name;
  final Object? Function(List<Object?> args, Object? self) call;

  /// Used by `new`.
  final Object? Function(List<Object?> args)? construct;
  final Map<String, Object?>? properties;
}

/// Key that compares like `===`, with NaN equal to itself.
class _Key {
  const _Key(this.value);
  final Object? value;

  @override
  bool operator ==(Object other) {
    if (other is! _Key) return false;
    final a = value, b = other.value;
    if (a is double && b is double && a.isNaN && b.isNaN) return true;
    return strictEquals(a, b);
  }

  @override
  int get hashCode => value is String || value is bool || value is double
      ? value.hashCode
      : identityHashCode(value);
}

class JsMap {
  final _entries = <_Key, Object?>{};

  int get size => _entries.length;
  Object? get(Object? key) {
    final k = _Key(key);
    return _entries.containsKey(k) ? _entries[k] : undefined;
  }

  bool has(Object? key) => _entries.containsKey(_Key(key));
  void set(Object? key, Object? value) => _entries[_Key(key)] = value;
  bool delete(Object? key) {
    final had = has(key);
    _entries.remove(_Key(key));
    return had;
  }

  void clear() => _entries.clear();
  List<Object?> get keys => [for (final k in _entries.keys) k.value];
  List<Object?> get values => [..._entries.values];
  List<Object?> get entries => [
    for (final e in _entries.entries) <Object?>[e.key.value, e.value],
  ];
}

class JsSet {
  final _map = JsMap();

  int get size => _map.size;
  bool has(Object? value) => _map.has(value);
  void add(Object? value) => _map.set(value, value);
  bool delete(Object? value) => _map.delete(value);
  void clear() => _map.clear();
  List<Object?> get values => _map.keys;
}

bool truthy(Object? v) => switch (v) {
  null || undefined => false,
  final bool b => b,
  final double d => d != 0 && !d.isNaN,
  final String s => s.isNotEmpty,
  _ => true,
};

bool strictEquals(Object? a, Object? b) => switch (a) {
  double() || String() || bool() => a == b,
  _ => identical(a, b),
};

bool looseEquals(Object? a, Object? b) {
  final aEmpty = a == null || a == undefined;
  final bEmpty = b == null || b == undefined;
  if (aEmpty || bEmpty) return aEmpty && bEmpty;
  if (a.runtimeType == b.runtimeType) return strictEquals(a, b);
  final aSimple = a is double || a is bool || a is String;
  final bSimple = b is double || b is bool || b is String;
  if (!aSimple && !bSimple) return identical(a, b);
  if (!aSimple) return looseEquals(display(a), b);
  if (!bSimple) return looseEquals(a, display(b));
  return toNumber(a) == toNumber(b);
}

/// Structural equality for test expectations.
bool deepEquals(Object? a, Object? b) => switch ((a, b)) {
  (final List<Object?> x, final List<Object?> y) =>
    x.length == y.length &&
        [
          for (var i = 0; i < x.length; i++) i,
        ].every((i) => deepEquals(x[i], y[i])),
  (final Map<String, Object?> x, final Map<String, Object?> y) =>
    x.length == y.length &&
        x.keys.every((k) => y.containsKey(k) && deepEquals(x[k], y[k])),
  (final double x, final double y) =>
    x == y || x.isNaN && y.isNaN || (x - y).abs() < 1e-9,
  _ => strictEquals(a, b),
};

double toNumber(Object? v) => switch (v) {
  final double d => d,
  null => 0,
  final bool b => b ? 1 : 0,
  final String s =>
    s.trim().isEmpty
        ? 0
        : s.trim().startsWith('0x')
        ? int.tryParse(s.trim())?.toDouble() ?? double.nan
        : double.tryParse(s.trim()) ?? double.nan,
  final List<Object?> l when l.isEmpty => 0,
  final List<Object?> l when l.length == 1 => toNumber(l.first),
  _ => double.nan,
};

/// 32-bit integer used by the bitwise operators.
int toInt32(Object? v) {
  final n = toNumber(v);
  return n.isFinite ? n.truncate().toSigned(32) : 0;
}

String numberText(double d) {
  if (d.isNaN) return 'NaN';
  if (d.isInfinite) return d > 0 ? 'Infinity' : '-Infinity';
  if (d == 0) return '0';
  return d == d.truncateToDouble() && d.abs() < 1e21
      ? BigInt.from(d).toString()
      : '$d';
}

/// Conversion to a string, as in `'' + value`.
String display(Object? v) => switch (v) {
  final String s => s,
  final double d => numberText(d),
  null => 'null',
  undefined => 'undefined',
  final bool b => '$b',
  final List<Object?> l =>
    l.map((e) => e == null || e == undefined ? '' : display(e)).join(','),
  final JsFunction f => 'function ${f.name}() { ... }',
  _ => '[object Object]',
};

/// Readable form for the console and test results.
String inspect(Object? v, {int depth = 0}) {
  if (depth > 4) return '...';
  String inner(Object? e) => inspect(e, depth: depth + 1);
  return switch (v) {
    final String s =>
      "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll('\n', r'\n')}'",
    final List<Object?> l =>
      '[${l.take(50).map(inner).join(', ')}${l.length > 50 ? ', ...' : ''}]',
    final Map<String, Object?> m =>
      m.isEmpty
          ? '{}'
          : '{ ${m.entries.map((e) => '${e.key}: ${inner(e.value)}').join(', ')} }',
    final JsMap m =>
      'Map { ${m.entries.map((e) => '${inner((e! as List<Object?>)[0])} => ${inner((e as List<Object?>)[1])}').join(', ')} }',
    final JsSet s => 'Set { ${s.values.map(inner).join(', ')} }',
    final JsFunction f => '[Function ${f.name.isEmpty ? 'anonymous' : f.name}]',
    _ => display(v),
  };
}

/// Turns decoded JSON into runtime values. Copies lists and maps.
Object? fromJsonValue(Object? json) => switch (json) {
  final num n => n.toDouble(),
  final List<dynamic> l => <Object?>[for (final e in l) fromJsonValue(e)],
  final Map<String, dynamic> m => <String, Object?>{
    for (final e in m.entries) e.key: fromJsonValue(e.value),
  },
  _ => json,
};
