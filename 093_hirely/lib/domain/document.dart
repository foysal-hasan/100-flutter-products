import 'package:hirely/core/core.dart';

enum DocumentKind {
  cv('CV', Icons.description_outlined),
  letter('Cover letter', Icons.edit_note_rounded);

  const DocumentKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// A CV summary or a cover letter template.
class Document extends Entity {
  const Document({
    required this.id,
    required this.kind,
    required this.name,
    required this.body,
    required this.updated,
  });

  @override
  final String id;
  final DocumentKind kind;
  final String name;

  /// Letters may contain `{company}`, `{role}` and `{name}`.
  final String body;
  final DateTime updated;

  int get words =>
      body.trim().isEmpty ? 0 : body.trim().split(RegExp(r'\s+')).length;

  @override
  List<Object?> get props => [id, kind, name, body, updated];
}

/// Replaces the placeholders of a letter.
String fillLetter(
  String template, {
  required String company,
  required String role,
  required String name,
}) => template
    .replaceAll('{company}', company)
    .replaceAll('{role}', role)
    .replaceAll('{name}', name);
