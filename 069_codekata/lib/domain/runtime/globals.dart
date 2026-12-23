import 'dart:convert';
import 'dart:math' as math;

import 'builtins.dart';
import 'scope.dart';
import 'values.dart';

/// Adds the standard objects and `console` to [scope].
void declareGlobals(Scope scope) {
  final rt = scope.runtime;
  Object? at(List<Object?> a, [int i = 0]) => i < a.length ? a[i] : undefined;
  JsFunction function(String name, Object? Function(List<Object?>) body) =>
      JsFunction(name, (a, _) => body(a));
  Map<String, Object?> group(
    Map<String, Object? Function(List<Object?>)> methods,
  ) => {for (final m in methods.entries) m.key: function(m.key, m.value)};
  Object? Function(List<Object?>) real(double Function(double) f) =>
      (a) => f(toNumber(at(a)));

  Object? log(List<Object?> a) {
    if (rt.console.length < 200) {
      rt.console.add(a.map((v) => v is String ? v : inspect(v)).join(' '));
    }
    return undefined;
  }

  List<Object?> filled(List<Object?> a) {
    if (a.length != 1 || a[0] is! double) return [...a];
    final length = toNumber(a[0]);
    if (length < 0 || length != length.truncateToDouble()) {
      throw rt.fail('RangeError', 'Invalid array length');
    }
    rt.checkLength(length.toInt());
    return List<Object?>.filled(length.toInt(), undefined, growable: true);
  }

  final values = <String, Object?>{
    'NaN': double.nan,
    'Infinity': double.infinity,
    'console': group({'log': log, 'error': log, 'warn': log, 'info': log}),
    'Math': <String, Object?>{
      'PI': math.pi,
      'E': math.e,
      ...group({
        'floor': real((v) => v.floorToDouble()),
        'ceil': real((v) => v.ceilToDouble()),
        // Halves round up, also for negative numbers.
        'round': real((v) => (v + 0.5).floorToDouble()),
        'trunc': real((v) => v.truncateToDouble()),
        'abs': real((v) => v.abs()),
        'sqrt': real(math.sqrt),
        'cbrt': real((v) => v.sign * math.pow(v.abs(), 1 / 3)),
        'sign': real((v) => v.sign),
        'log': real(math.log),
        'log2': real((v) => math.log(v) / math.ln2),
        'log10': real((v) => math.log(v) / math.ln10),
        'pow': (a) => math.pow(toNumber(at(a)), toNumber(at(a, 1))).toDouble(),
        'max': (a) =>
            a.map(toNumber).fold<double>(double.negativeInfinity, _max),
        'min': (a) => a.map(toNumber).fold<double>(double.infinity, _min),
        'random': (_) => math.Random().nextDouble(),
      }),
    },
    'Object': JsFunction(
      'Object',
      (a, _) => at(a),
      properties: group({
        'keys': (a) => <Object?>[...keysOf(at(a))],
        'values': (a) => <Object?>[
          for (final k in keysOf(at(a))) readMember(rt, at(a), k),
        ],
        'entries': (a) => <Object?>[
          for (final k in keysOf(at(a))) <Object?>[k, readMember(rt, at(a), k)],
        ],
        'assign': (a) {
          final target = at(a);
          for (final source in a.skip(1)) {
            for (final k in keysOf(source)) {
              writeMember(rt, target, k, readMember(rt, source, k));
            }
          }
          return target;
        },
        'fromEntries': (a) => <String, Object?>{
          for (final e in iterate(rt, at(a)))
            display(iterate(rt, e).firstOrNull): iterate(rt, e).elementAt(1),
        },
        'freeze': at,
      }),
    ),
    'Array': JsFunction(
      'Array',
      (a, _) => filled(a),
      construct: filled,
      properties: group({
        'isArray': (a) => at(a) is List,
        'of': (a) => <Object?>[...a],
        'from': (a) {
          final source = at(a);
          final items = source is Map<String, Object?>
              ? filled([toNumber(source['length'] ?? 0.0)])
              : [...iterate(rt, source)];
          return switch (at(a, 1)) {
            final JsFunction f => <Object?>[
              for (final (i, v) in items.indexed)
                rt.invoke(f, [v, i.toDouble()]),
            ],
            _ => items,
          };
        },
      }),
    ),
    'Number': JsFunction(
      'Number',
      (a, _) => a.isEmpty ? 0.0 : toNumber(a[0]),
      properties: {
        'MAX_SAFE_INTEGER': 9007199254740991.0,
        'MIN_SAFE_INTEGER': -9007199254740991.0,
        'EPSILON': 2.220446049250313e-16,
        ...group({
          'isInteger': (a) => switch (at(a)) {
            final double d => d.isFinite && d == d.truncateToDouble(),
            _ => false,
          },
          'isFinite': (a) => at(a) is double && (at(a)! as double).isFinite,
          'isNaN': (a) => at(a) is double && (at(a)! as double).isNaN,
          'parseInt': _parseInt,
          'parseFloat': _parseFloat,
        }),
      },
    ),
    'String': JsFunction(
      'String',
      (a, _) => a.isEmpty ? '' : display(a[0]),
      properties: group({
        'fromCharCode': (a) =>
            String.fromCharCodes(a.map((v) => toNumber(v).toInt() & 0xFFFF)),
      }),
    ),
    'Boolean': function('Boolean', (a) => truthy(at(a))),
    'parseInt': function('parseInt', _parseInt),
    'parseFloat': function('parseFloat', _parseFloat),
    'isNaN': function('isNaN', (a) => toNumber(at(a)).isNaN),
    'JSON': group({
      'stringify': (a) =>
          at(a) == undefined ? undefined : jsonEncode(_json(at(a))),
      'parse': (a) {
        try {
          return fromJsonValue(jsonDecode(display(at(a))));
        } on FormatException {
          throw rt.fail('SyntaxError', 'This is not valid JSON');
        }
      },
    }),
    'Map': JsFunction(
      'Map',
      (a, _) => throw rt.fail('TypeError', 'Use new Map()'),
      construct: (a) {
        final map = JsMap();
        if (at(a) case final source? when source != undefined) {
          for (final e in iterate(rt, source)) {
            final pair = iterate(rt, e);
            map.set(at(pair), at(pair, 1));
          }
        }
        return map;
      },
    ),
    'Set': JsFunction(
      'Set',
      (a, _) => throw rt.fail('TypeError', 'Use new Set()'),
      construct: (a) {
        final set = JsSet();
        if (at(a) case final source? when source != undefined) {
          iterate(rt, source).forEach(set.add);
        }
        return set;
      },
    ),
    for (final name in const ['Error', 'TypeError', 'RangeError'])
      name: JsFunction(
        name,
        (a, _) => _error(name, at(a)),
        construct: (a) => _error(name, at(a)),
      ),
  };
  for (final e in values.entries) {
    scope.declare(e.key, e.value);
  }
}

Map<String, Object?> _error(String name, Object? message) => {
  'name': name,
  'message': message == undefined ? '' : display(message),
};

double _max(double a, double b) =>
    a.isNaN || b.isNaN ? double.nan : math.max(a, b);
double _min(double a, double b) =>
    a.isNaN || b.isNaN ? double.nan : math.min(a, b);

Object? _json(Object? v) => switch (v) {
  final double d =>
    !d.isFinite
        ? null
        : d == d.truncateToDouble() && d.abs() < 1e15
        ? d.toInt()
        : d,
  final List<Object?> l => [for (final e in l) _json(e)],
  final Map<String, Object?> m => {
    for (final e in m.entries)
      if (e.value != undefined && e.value is! JsFunction) e.key: _json(e.value),
  },
  undefined || JsFunction() => null,
  JsMap() || JsSet() => <String, Object?>{},
  _ => v,
};

Object? _parseInt(List<Object?> a) {
  final radix = a.length > 1 ? toNumber(a[1]) : 10.0;
  final base = radix.isNaN || radix == 0 ? 10 : radix.toInt();
  if (base < 2 || base > 36 || a.isEmpty) return double.nan;
  final text = display(a[0]).trim().toLowerCase();
  final match = RegExp(r'^([+-]?)([0-9a-z]+)').firstMatch(text);
  if (match == null) return double.nan;
  // Longest prefix made of digits of this base.
  var digits = '';
  for (final c in match[2]!.split('')) {
    if (int.tryParse(c, radix: base) == null) break;
    digits += c;
  }
  if (digits.isEmpty) return double.nan;
  final value = BigInt.parse(digits, radix: base).toDouble();
  return match[1] == '-' ? -value : value;
}

Object? _parseFloat(List<Object?> a) {
  final match = RegExp(
    r'^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?',
  ).firstMatch(a.isEmpty ? '' : display(a[0]).trim());
  if (match == null) return double.nan;
  final text = match[0]!;
  return double.tryParse(text.endsWith('.') ? '${text}0' : text) ?? double.nan;
}
