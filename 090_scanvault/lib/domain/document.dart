import 'package:scanvault/core/core.dart';

import 'geometry.dart';
import 'signature.dart';

enum DocumentKind {
  receipt('Receipt'),
  invoice('Invoice'),
  contract('Contract'),
  identity('Identity'),
  letter('Letter'),
  note('Note');

  const DocumentKind(this.label);

  final String label;
}

enum PageFilter {
  original('Original'),
  enhanced('Clean'),
  grey('Grey'),
  blackWhite('B & W');

  const PageFilter(this.label);

  final String label;
}

/// One scanned page. [lines] is the recognised text in a small markup that the
/// page painter understands:
///
/// `# ` heading, `a | b` two columns, `---` rule, `@card` identity card.
class DocPage extends Equatable {
  const DocPage({
    required this.lines,
    this.filter = PageFilter.enhanced,
    this.quarterTurns = 0,
    this.crop = Quad.full,
    this.stamps = const [],
  });

  final List<String> lines;
  final PageFilter filter;
  final int quarterTurns;

  /// Visible part of the sheet.
  final Quad crop;
  final List<Stamp> stamps;

  /// Recognised text without markup.
  String get text => lines
      .where((line) => line != '---' && !line.startsWith('@'))
      .map((line) => line.replaceFirst('# ', '').replaceAll(' | ', ' '))
      .join('\n');

  DocPage copyWith({
    PageFilter? filter,
    int? quarterTurns,
    Quad? crop,
    List<Stamp>? stamps,
  }) => DocPage(
    lines: lines,
    filter: filter ?? this.filter,
    quarterTurns: (quarterTurns ?? this.quarterTurns) % 4,
    crop: crop ?? this.crop,
    stamps: stamps ?? this.stamps,
  );

  @override
  List<Object?> get props => [lines, filter, quarterTurns, crop, stamps];
}

class ScanDocument extends Entity {
  const ScanDocument({
    required this.id,
    required this.title,
    required this.folderId,
    required this.kind,
    required this.pages,
    required this.tags,
    required this.createdAt,
    this.amountCents,
    this.expiresOn,
    this.isStarred = false,
    this.isLocked = false,
    this.deletedAt,
  });

  @override
  final String id;
  final String title;
  final String folderId;
  final DocumentKind kind;

  /// Never empty.
  final List<DocPage> pages;
  final List<String> tags;
  final DateTime createdAt;
  final int? amountCents;

  /// Last valid day.
  final DateTime? expiresOn;
  final bool isStarred;

  /// Shown only inside the vault.
  final bool isLocked;

  /// Set while the document is in the bin.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Listed in folders, search and home.
  bool get isVisible => !isDeleted && !isLocked;

  String get text => pages.map((page) => page.text).join('\n');

  /// Zero on the last valid day, negative afterwards.
  int? daysLeft(DateTime now) => expiresOn == null
      ? null
      : DateTime.utc(
          expiresOn!.year,
          expiresOn!.month,
          expiresOn!.day,
        ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Days until the bin removes it for good.
  int daysInBin(DateTime now, int retentionDays) =>
      (retentionDays - now.difference(deletedAt!).inDays).clamp(
        0,
        retentionDays,
      );

  ScanDocument copyWith({
    String? title,
    String? folderId,
    DocumentKind? kind,
    List<DocPage>? pages,
    List<String>? tags,
    int? Function()? amountCents,
    DateTime? Function()? expiresOn,
    bool? isStarred,
    bool? isLocked,
    DateTime? Function()? deletedAt,
  }) => ScanDocument(
    id: id,
    title: title ?? this.title,
    folderId: folderId ?? this.folderId,
    kind: kind ?? this.kind,
    pages: pages ?? this.pages,
    tags: tags ?? this.tags,
    createdAt: createdAt,
    amountCents: amountCents == null ? this.amountCents : amountCents(),
    expiresOn: expiresOn == null ? this.expiresOn : expiresOn(),
    isStarred: isStarred ?? this.isStarred,
    isLocked: isLocked ?? this.isLocked,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
  );

  @override
  List<Object?> get props => [
    id,
    title,
    folderId,
    kind,
    pages,
    tags,
    createdAt,
    amountCents,
    expiresOn,
    isStarred,
    isLocked,
    deletedAt,
  ];
}

/// Moves pages from [at] onwards into a new document. [at] must leave at least
/// one page on both sides.
(ScanDocument, ScanDocument) splitDocument(
  ScanDocument document,
  int at, {
  required String newId,
  required DateTime now,
}) {
  assert(at > 0 && at < document.pages.length);
  return (
    document.copyWith(pages: document.pages.sublist(0, at)),
    ScanDocument(
      id: newId,
      title: '${document.title}, part 2',
      folderId: document.folderId,
      kind: document.kind,
      pages: document.pages.sublist(at),
      tags: document.tags,
      createdAt: now,
      isLocked: document.isLocked,
    ),
  );
}

/// Appends the pages and tags of [others] to [first], in order.
ScanDocument mergeDocuments(
  ScanDocument first,
  Iterable<ScanDocument> others,
) => first.copyWith(
  pages: [...first.pages, for (final other in others) ...other.pages],
  tags: {...first.tags, for (final other in others) ...other.tags}.toList(),
);
