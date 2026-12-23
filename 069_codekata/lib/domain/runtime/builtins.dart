import 'dart:math' as math;

import 'array_methods.dart';
import 'scope.dart';
import 'string_methods.dart';
import 'values.dart';

export 'globals.dart';

/// Assigning this removes the property.
const deleted = Object();

String typeName(Object? v) => switch (v) {
  undefined => 'undefined',
  double() => 'number',
  String() => 'string',
  bool() => 'boolean',
  JsFunction() => 'function',
  _ => 'object',
};

Object? binary(Runtime rt, String operator, Object? a, Object? b) {
  switch (operator) {
    case '+':
      if (a is double && b is double) return a + b;
      final isText =
          a is String || b is String || a is List || b is List || a is Map;
      if (!isText && b is! Map) return toNumber(a) + toNumber(b);
      final text = display(a) + display(b);
      rt.checkLength(text.length);
      return text;
    case '-':
      return toNumber(a) - toNumber(b);
    case '*':
      return toNumber(a) * toNumber(b);
    case '/':
      return toNumber(a) / toNumber(b);
    case '%':
      return toNumber(a).remainder(toNumber(b));
    case '**':
      return math.pow(toNumber(a), toNumber(b)).toDouble();
    case '===':
      return strictEquals(a, b);
    case '!==':
      return !strictEquals(a, b);
    case '==':
      return looseEquals(a, b);
    case '!=':
      return !looseEquals(a, b);
    case '<' || '>' || '<=' || '>=':
      return _compare(operator, a, b);
    case '&':
      return (toInt32(a) & toInt32(b)).toDouble();
    case '|':
      return (toInt32(a) | toInt32(b)).toDouble();
    case '^':
      return (toInt32(a) ^ toInt32(b)).toDouble();
    case '<<':
      return (toInt32(a) << (toInt32(b) & 31)).toSigned(32).toDouble();
    case '>>':
      return (toInt32(a) >> (toInt32(b) & 31)).toDouble();
    case '>>>':
      return (toInt32(a).toUnsigned(32) >> (toInt32(b) & 31)).toDouble();
    case 'in':
      return keysOf(b).contains(display(a));
    default:
      throw rt.fail('SyntaxError', '"$operator" is not available in CodeKata');
  }
}

bool _compare(String operator, Object? a, Object? b) {
  if (a is String && b is String) {
    final order = a.compareTo(b);
    return switch (operator) {
      '<' => order < 0,
      '>' => order > 0,
      '<=' => order <= 0,
      _ => order >= 0,
    };
  }
  final x = toNumber(a), y = toNumber(b);
  return switch (operator) {
    '<' => x < y,
    '>' => x > y,
    '<=' => x <= y,
    _ => x >= y,
  };
}

/// Values visited by `for...of`, spread and array patterns.
List<Object?> iterate(Runtime rt, Object? v) => switch (v) {
  final List<Object?> l => l,
  final String s => [for (final r in s.runes) String.fromCharCode(r)],
  final JsMap m => m.entries,
  final JsSet s => s.values,
  _ => throw rt.fail('TypeError', '${inspect(v)} is not iterable'),
};

List<String> keysOf(Object? v) => switch (v) {
  final Map<String, Object?> m => [...m.keys],
  final List<Object?> l => [for (var i = 0; i < l.length; i++) '$i'],
  final String s => [for (var i = 0; i < s.length; i++) '$i'],
  _ => const [],
};

/// Position named by [key], or null when it is not a valid index.
int? _index(Object? key) {
  final n = key is String ? double.tryParse(key) : key;
  return n is double && n >= 0 && n == n.truncateToDouble() ? n.toInt() : null;
}

Object? readMember(Runtime rt, Object? target, Object? key) {
  if (target == null || target == undefined) {
    throw rt.fail(
      'TypeError',
      'Cannot read ${inspect(key)} of ${display(target)}',
    );
  }
  final name = display(key);
  switch (target) {
    case final List<Object?> l:
      if (_index(key) case final i?) return i < l.length ? l[i] : undefined;
      if (name == 'length') return l.length.toDouble();
      return arrayMethod(rt, l, name) ?? undefined;
    case final String s:
      if (_index(key) case final i?) return i < s.length ? s[i] : undefined;
      if (name == 'length') return s.length.toDouble();
      return stringMethod(rt, s, name) ?? undefined;
    case final Map<String, Object?> m:
      if (m.containsKey(name)) return m[name];
      return name == 'hasOwnProperty'
          ? JsFunction(name, (a, _) => m.containsKey(display(a.firstOrNull)))
          : undefined;
    case final double d:
      return _numberMethod(d, name);
    case final JsMap m:
      return _mapMethod(rt, m, name);
    case final JsSet s:
      return _setMethod(rt, s, name);
    case final JsFunction f:
      return f.properties?[name] ??
          switch (name) {
            'name' => f.name,
            'call' => JsFunction(
              name,
              (a, _) => rt.invoke(f, a.skip(1).toList(), a.firstOrNull),
            ),
            _ => undefined,
          };
    default:
      return undefined;
  }
}

void writeMember(Runtime rt, Object? target, Object? key, Object? value) {
  final name = display(key);
  switch (target) {
    case final List<Object?> l:
      if (name == 'length') {
        final length = toNumber(value).toInt();
        rt.checkLength(length);
        while (l.length > length) {
          l.removeLast();
        }
        while (l.length < length) {
          l.add(undefined);
        }
        return;
      }
      final i = _index(key);
      if (i == null) {
        throw rt.fail('TypeError', 'An array has no property ${inspect(key)}');
      }
      rt.checkLength(i);
      while (l.length <= i) {
        l.add(undefined);
      }
      l[i] = value == deleted ? undefined : value;
    case final Map<String, Object?> m:
      value == deleted ? m.remove(name) : m[name] = value;
    case null || undefined:
      throw rt.fail('TypeError', 'Cannot set $name of ${display(target)}');
    default:
      // Strings and numbers ignore writes, as in JavaScript.
      break;
  }
}

Object? _numberMethod(double d, String name) => switch (name) {
  'toFixed' => JsFunction(
    name,
    (a, _) =>
        d.toStringAsFixed(a.isEmpty ? 0 : toNumber(a[0]).toInt().clamp(0, 20)),
  ),
  'toString' => JsFunction(name, (a, _) {
    final radix = a.isEmpty ? 10 : toNumber(a[0]).toInt();
    return radix == 10 || d != d.truncateToDouble() || radix < 2 || radix > 36
        ? numberText(d)
        : d.toInt().toRadixString(radix);
  }),
  _ => undefined,
};

Object? _mapMethod(Runtime rt, JsMap m, String name) => switch (name) {
  'size' => m.size.toDouble(),
  'get' => JsFunction(name, (a, _) => m.get(a.firstOrNull)),
  'has' => JsFunction(name, (a, _) => m.has(a.firstOrNull)),
  'set' => JsFunction(name, (a, _) {
    rt.checkLength(m.size);
    m.set(a.firstOrNull, a.length > 1 ? a[1] : undefined);
    return m;
  }),
  'delete' => JsFunction(name, (a, _) => m.delete(a.firstOrNull)),
  'clear' => JsFunction(name, (a, _) {
    m.clear();
    return undefined;
  }),
  'keys' => JsFunction(name, (_, _) => m.keys),
  'values' => JsFunction(name, (_, _) => m.values),
  'entries' => JsFunction(name, (_, _) => m.entries),
  'forEach' => JsFunction(name, (a, _) {
    for (final e in m.entries) {
      final [key, value] = e! as List<Object?>;
      rt.invoke(a[0]! as JsFunction, [value, key, m]);
    }
    return undefined;
  }),
  _ => undefined,
};

Object? _setMethod(Runtime rt, JsSet s, String name) => switch (name) {
  'size' => s.size.toDouble(),
  'has' => JsFunction(name, (a, _) => s.has(a.firstOrNull)),
  'add' => JsFunction(name, (a, _) {
    rt.checkLength(s.size);
    s.add(a.isEmpty ? undefined : a[0]);
    return s;
  }),
  'delete' => JsFunction(name, (a, _) => s.delete(a.firstOrNull)),
  'clear' => JsFunction(name, (a, _) {
    s.clear();
    return undefined;
  }),
  'values' || 'keys' => JsFunction(name, (_, _) => s.values),
  'forEach' => JsFunction(name, (a, _) {
    for (final v in s.values) {
      rt.invoke(a[0]! as JsFunction, [v, v, s]);
    }
    return undefined;
  }),
  _ => undefined,
};
