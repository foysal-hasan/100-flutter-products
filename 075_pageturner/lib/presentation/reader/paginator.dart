import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';

/// Part of a chapter that fits on one screen.
class PageSlice extends Equatable {
  const PageSlice(this.chapter, this.start, this.end);

  final int chapter;

  /// Character range within the chapter; [end] is exclusive.
  final int start;
  final int end;

  bool get opensChapter => start == 0;

  Locator get at => Locator(chapter, start);

  @override
  List<Object?> get props => [chapter, start, end];
}

/// Space above the text on the first page of a chapter.
const chapterHeadingHeight = 132.0;

/// Splits [book] into pages of [size] by measuring real line breaks, so no line
/// is ever cut. Every chapter starts on a new page.
List<PageSlice> paginate(
  Book book, {
  required Size size,
  required TextStyle style,
}) {
  final pages = <PageSlice>[];
  for (final (c, chapter) in book.chapters.indexed) {
    final text = chapter.text;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    var start = 0;
    var used = chapterHeadingHeight;
    var top = 0.0;
    for (final line in painter.computeLineMetrics()) {
      if (used + line.height > size.height) {
        final next = painter
            .getPositionForOffset(Offset(0, top + line.height / 2))
            .offset;
        // An empty paragraph line at the top of a page would look like a gap.
        final isBlank = next < text.length && text[next] == '\n';
        if (next > start) {
          pages.add(PageSlice(c, start, next));
          start = isBlank ? next + 1 : next;
          used = isBlank ? -line.height : 0;
        }
      }
      used += line.height;
      top += line.height;
    }
    painter.dispose();
    if (start < text.length) pages.add(PageSlice(c, start, text.length));
  }
  return pages;
}

/// Index of the page that contains [at].
int pageOf(List<PageSlice> pages, Locator at) {
  final index = pages.lastIndexWhere((p) => !(p.at > at));
  return index < 0 ? 0 : index;
}
