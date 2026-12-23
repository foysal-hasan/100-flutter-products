import 'scope.dart';
import 'values.dart';

/// Start or end position given to slice-like methods. Negative values count
/// from the end.
int clampIndex(List<Object?> args, int i, int length, int fallback) {
  if (args.length <= i || args[i] == undefined) return fallback;
  final n = toNumber(args[i]);
  if (n.isNaN) return 0;
  final at = n.clamp(-length, length).toInt();
  return at < 0 ? length + at : at;
}

/// The method [name] of array [l], or null when there is none.
JsFunction? arrayMethod(Runtime rt, List<Object?> l, String name) {
  JsFunction method(Object? Function(List<Object?> a) body) =>
      JsFunction(name, (a, _) {
        rt.tick();
        return body(a);
      });
  Object? visit(List<Object?> a, int i, [List<Object?> before = const []]) {
    final f = a.firstOrNull;
    if (f is! JsFunction) {
      throw rt.fail('TypeError', '$name needs a function');
    }
    return rt.invoke(f, [...before, l[i], i.toDouble(), l]);
  }

  bool holds(List<Object?> a, int i) => truthy(visit(a, i));
  Object? first(List<Object?> a) => a.isEmpty ? undefined : a[0];

  return switch (name) {
    'push' => method((a) {
      rt.checkLength(l.length + a.length);
      l.addAll(a);
      return l.length.toDouble();
    }),
    'pop' => method((_) => l.isEmpty ? undefined : l.removeLast()),
    'shift' => method((_) => l.isEmpty ? undefined : l.removeAt(0)),
    'unshift' => method((a) {
      rt.checkLength(l.length + a.length);
      l.insertAll(0, a);
      return l.length.toDouble();
    }),
    'map' => method(
      (a) => <Object?>[for (var i = 0; i < l.length; i++) visit(a, i)],
    ),
    'filter' => method(
      (a) => <Object?>[
        for (var i = 0; i < l.length; i++)
          if (holds(a, i)) l[i],
      ],
    ),
    'forEach' => method((a) {
      for (var i = 0; i < l.length; i++) {
        visit(a, i);
      }
      return undefined;
    }),
    'find' => method((a) {
      for (var i = 0; i < l.length; i++) {
        if (holds(a, i)) return l[i];
      }
      return undefined;
    }),
    'findIndex' => method((a) {
      for (var i = 0; i < l.length; i++) {
        if (holds(a, i)) return i.toDouble();
      }
      return -1.0;
    }),
    'some' => method((a) {
      for (var i = 0; i < l.length; i++) {
        if (holds(a, i)) return true;
      }
      return false;
    }),
    'every' => method((a) {
      for (var i = 0; i < l.length; i++) {
        if (!holds(a, i)) return false;
      }
      return true;
    }),
    'reduce' || 'reduceRight' => method((a) {
      final order = [for (var i = 0; i < l.length; i++) i];
      final path = name == 'reduce' ? order : order.reversed.toList();
      if (path.isEmpty && a.length < 2) {
        throw rt.fail(
          'TypeError',
          'Reduce of an empty array needs a start value',
        );
      }
      var sum = a.length > 1 ? a[1] : l[path.first];
      for (final i in path.skip(a.length > 1 ? 0 : 1)) {
        sum = visit(a, i, [sum]);
      }
      return sum;
    }),
    'includes' => method((a) {
      final v = first(a);
      return l.any(
        (e) =>
            strictEquals(e, v) ||
            e is double && e.isNaN && v is double && v.isNaN,
      );
    }),
    'indexOf' => method(
      (a) => l.indexWhere((e) => strictEquals(e, first(a))).toDouble(),
    ),
    'lastIndexOf' => method(
      (a) => l.lastIndexWhere((e) => strictEquals(e, first(a))).toDouble(),
    ),
    'at' => method((a) {
      final n = toNumber(first(a)).toInt();
      final i = n < 0 ? l.length + n : n;
      return i >= 0 && i < l.length ? l[i] : undefined;
    }),
    'join' => method((a) {
      final separator = first(a) == undefined ? ',' : display(a[0]);
      final text = l
          .map((e) => e == null || e == undefined ? '' : display(e))
          .join(separator);
      rt.checkLength(text.length);
      return text;
    }),
    'slice' => method((a) {
      final from = clampIndex(a, 0, l.length, 0);
      final to = clampIndex(a, 1, l.length, l.length);
      return <Object?>[...l.getRange(from, to < from ? from : to)];
    }),
    'splice' => method((a) {
      final from = clampIndex(a, 0, l.length, 0);
      final count = a.length < 2
          ? l.length - from
          : toNumber(a[1]).toInt().clamp(0, l.length - from);
      final removed = <Object?>[...l.getRange(from, from + count)];
      l.replaceRange(from, from + count, a.skip(2));
      return removed;
    }),
    'concat' => method((a) {
      final out = <Object?>[...l];
      for (final v in a) {
        v is List<Object?> ? out.addAll(v) : out.add(v);
      }
      rt.checkLength(out.length);
      return out;
    }),
    'reverse' => method((_) {
      final copy = l.reversed.toList();
      l.setAll(0, copy);
      return l;
    }),
    'fill' => method((a) {
      final to = clampIndex(a, 2, l.length, l.length);
      for (var i = clampIndex(a, 1, l.length, 0); i < to; i++) {
        l[i] = first(a);
      }
      return l;
    }),
    'flat' => method((a) {
      final depth = a.isEmpty ? 1.0 : toNumber(a[0]);
      return _flatten(l, depth);
    }),
    'flatMap' => method(
      (a) => _flatten([for (var i = 0; i < l.length; i++) visit(a, i)], 1),
    ),
    'sort' => method((a) {
      final f = first(a);
      final indexed = [for (final (i, v) in l.indexed) (i, v)]
        ..sort((x, y) {
          final order = f is JsFunction
              ? toNumber(rt.invoke(f, [x.$2, y.$2]))
              : display(x.$2).compareTo(display(y.$2)).toDouble();
          // Equal elements keep their order.
          return order == 0 || order.isNaN
              ? x.$1.compareTo(y.$1)
              : order < 0
              ? -1
              : 1;
        });
      l.setAll(0, [for (final (_, v) in indexed) v]);
      return l;
    }),
    'keys' => method(
      (_) => <Object?>[for (var i = 0; i < l.length; i++) i.toDouble()],
    ),
    'values' => method((_) => <Object?>[...l]),
    'entries' => method(
      (_) => <Object?>[
        for (final (i, v) in l.indexed) <Object?>[i.toDouble(), v],
      ],
    ),
    'toString' => method((_) => display(l)),
    _ => null,
  };
}

List<Object?> _flatten(List<Object?> source, double depth) => [
  for (final v in source)
    if (v is List<Object?> && depth >= 1) ..._flatten(v, depth - 1) else v,
];
