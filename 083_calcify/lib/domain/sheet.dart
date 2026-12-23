import 'package:calcify/core/core.dart';

import 'expression.dart';

/// A page of calculations that reads like a note.
class Sheet extends Entity {
  const Sheet({
    required this.id,
    required this.title,
    required this.text,
    required this.updatedAt,
  });

  @override
  final String id;
  final String title;
  final String text;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, title, text, updatedAt];
}

enum LineKind { blank, heading, note, value, total, error }

class SheetLine extends Equatable {
  const SheetLine(this.kind, {this.value, this.message});

  final LineKind kind;
  final double? value;

  /// Why the line has no value.
  final String? message;

  @override
  List<Object?> get props => [kind, value, message];
}

/// Evaluates a sheet from top to bottom.
///
/// `# text` starts a section, `label: 2+2` adds a label, `rent = 1200` names a
/// value, `prev` is the value above and `total` adds up the section so far.
List<SheetLine> evaluateSheet(
  String text, {
  bool degrees = true,
  Map<String, double> variables = const {},
}) {
  final names = {...variables};
  var section = <double>[];
  double? previous;

  SheetLine line(String raw) {
    final source = raw.trim();
    if (source.isEmpty) return const SheetLine(LineKind.blank);
    if (source.startsWith('#')) {
      section = [];
      return const SheetLine(LineKind.heading);
    }
    final assignment = RegExp(r'^([A-Za-z]+)\s*=(.*)$').firstMatch(source);
    final labelled = RegExp(r'^[^:]*:(.*)$').firstMatch(source);
    final body = (assignment?[2] ?? labelled?[1] ?? source)
        .toLowerCase()
        .replaceAll(RegExp(r'[$€£]'), '')
        .replaceAllMapped(RegExp(r'(\d),(?=\d{3})'), (m) => m[1]!)
        .trim();
    if (body.isEmpty) return const SheetLine(LineKind.note);
    final isTotal = body == 'total';
    final sum = section.fold<double>(0, (a, b) => a + b);
    try {
      final value = evaluate(
        body,
        degrees: degrees,
        variables: {...names, 'total': sum, 'prev': ?previous},
      );
      if (assignment != null) {
        final name = assignment[1]!.toLowerCase();
        final error = variableNameError(name, const []);
        if (error != null) return SheetLine(LineKind.error, message: error);
        names[name] = value;
      }
      previous = value;
      // A subtotal is a result of the section, not another item in it.
      if (!isTotal) section.add(value);
      return SheetLine(isTotal ? LineKind.total : LineKind.value, value: value);
    } on FormatException catch (error) {
      final isProse =
          assignment == null &&
          labelled == null &&
          !source.contains(RegExp(r'[\d+×÷*/=]'));
      return isProse
          ? const SheetLine(LineKind.note)
          : SheetLine(LineKind.error, message: error.message);
    }
  }

  return [for (final raw in text.split('\n')) line(raw)];
}

/// Last value of the sheet, shown in lists.
double? sheetResult(List<SheetLine> lines) =>
    lines.where((l) => l.value != null).lastOrNull?.value;
