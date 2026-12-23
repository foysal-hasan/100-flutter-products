import 'array_methods.dart';
import 'scope.dart';
import 'values.dart';

/// The method [name] of string [s], or null when there is none.
JsFunction? stringMethod(Runtime rt, String s, String name) {
  JsFunction method(Object? Function(List<Object?> a) body) =>
      JsFunction(name, (a, _) {
        rt.tick();
        return body(a);
      });
  String text(List<Object?> a, int i) =>
      display(i < a.length ? a[i] : undefined);
  int number(List<Object?> a, int i, int fallback) {
    if (i >= a.length || a[i] == undefined) return fallback;
    final n = toNumber(a[i]);
    return n.isNaN ? 0 : n.clamp(-1e9, 1e9).toInt();
  }

  String pad(List<Object?> a, {required bool atStart}) {
    final width = number(a, 0, 0);
    rt.checkLength(width);
    final fill = a.length > 1 ? text(a, 1) : ' ';
    final missing = width - s.length;
    if (missing <= 0 || fill.isEmpty) return s;
    final padding = (fill * (missing ~/ fill.length + 1)).substring(0, missing);
    return atStart ? '$padding$s' : '$s$padding';
  }

  String replacement(List<Object?> a, int at) =>
      a.length > 1 && a[1] is JsFunction
      ? display(rt.invoke(a[1]! as JsFunction, [text(a, 0), at.toDouble(), s]))
      : text(a, 1);

  return switch (name) {
    'toUpperCase' => method((_) => s.toUpperCase()),
    'toLowerCase' => method((_) => s.toLowerCase()),
    'trim' => method((_) => s.trim()),
    'trimStart' => method((_) => s.trimLeft()),
    'trimEnd' => method((_) => s.trimRight()),
    'charAt' => method((a) {
      final i = number(a, 0, 0);
      return i >= 0 && i < s.length ? s[i] : '';
    }),
    'at' => method((a) {
      final n = number(a, 0, 0);
      final i = n < 0 ? s.length + n : n;
      return i >= 0 && i < s.length ? s[i] : undefined;
    }),
    'charCodeAt' || 'codePointAt' => method((a) {
      final i = number(a, 0, 0);
      return i >= 0 && i < s.length ? s.codeUnitAt(i).toDouble() : double.nan;
    }),
    'includes' => method((a) => s.contains(text(a, 0))),
    'startsWith' => method((a) => s.startsWith(text(a, 0))),
    'endsWith' => method((a) => s.endsWith(text(a, 0))),
    'indexOf' => method((a) => s.indexOf(text(a, 0)).toDouble()),
    'lastIndexOf' => method((a) => s.lastIndexOf(text(a, 0)).toDouble()),
    'slice' => method((a) {
      final from = clampIndex(a, 0, s.length, 0);
      final to = clampIndex(a, 1, s.length, s.length);
      return to <= from ? '' : s.substring(from, to);
    }),
    'substring' => method((a) {
      final x = number(a, 0, 0).clamp(0, s.length);
      final y = number(a, 1, s.length).clamp(0, s.length);
      return x < y ? s.substring(x, y) : s.substring(y, x);
    }),
    'split' => method((a) {
      if (a.isEmpty || a[0] == undefined) return <Object?>[s];
      final separator = text(a, 0);
      return <Object?>[...s.split(separator)];
    }),
    'repeat' => method((a) {
      final count = number(a, 0, 0);
      if (count < 0) {
        throw rt.fail('RangeError', 'repeat needs a positive count');
      }
      rt.checkLength(count * s.length);
      return s * count;
    }),
    'padStart' => method((a) => pad(a, atStart: true)),
    'padEnd' => method((a) => pad(a, atStart: false)),
    'concat' => method((a) => s + a.map(display).join()),
    'replace' => method((a) {
      final at = s.indexOf(text(a, 0));
      return at < 0
          ? s
          : s.replaceRange(at, at + text(a, 0).length, replacement(a, at));
    }),
    'replaceAll' => method(
      (a) => s.replaceAllMapped(text(a, 0), (m) => replacement(a, m.start)),
    ),
    'localeCompare' => method((a) => s.compareTo(text(a, 0)).sign.toDouble()),
    'toString' => method((_) => s),
    _ => null,
  };
}
