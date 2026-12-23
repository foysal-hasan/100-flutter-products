import 'package:flutter/rendering.dart';
import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../cubits/settings_cubit.dart';
import 'paginator.dart';

/// One page of text with its highlights. Reports taps and long presses as
/// character positions within the chapter.
class PageText extends StatefulWidget {
  const PageText({
    super.key,
    required this.book,
    required this.page,
    required this.settings,
    required this.ink,
    required this.highlights,
    required this.onLongPress,
    required this.onTap,
  });

  final Book book;
  final PageSlice page;
  final ReaderSettings settings;
  final Color ink;
  final List<Highlight> highlights;
  final ValueChanged<int> onLongPress;

  /// [index] is null outside the text; [side] runs from 0 to 1 across the page.
  final void Function(int? index, double side) onTap;

  @override
  State<PageText> createState() => _PageTextState();
}

class _PageTextState extends State<PageText> {
  final _text = GlobalKey();

  int? _indexAt(Offset global) {
    final paragraph = _text.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) return null;
    final local = paragraph.globalToLocal(global);
    if (!(Offset.zero & paragraph.size).contains(local)) return null;
    return widget.page.start + paragraph.getPositionForOffset(local).offset;
  }

  List<TextSpan> _spans(String text) {
    final page = widget.page;
    // Trailing line breaks would render as extra empty lines.
    var end = page.end;
    while (end > page.start && text[end - 1] == '\n') {
      end--;
    }
    final marks =
        widget.highlights
            .where(
              (h) =>
                  h.chapter == page.chapter &&
                  h.start < end &&
                  h.end > page.start,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final spans = <TextSpan>[];
    var at = page.start;
    for (final mark in marks) {
      final from = mark.start.clamp(at, end);
      final to = mark.end.clamp(at, end);
      spans
        ..add(TextSpan(text: text.substring(at, from)))
        ..add(
          TextSpan(
            text: text.substring(from, to),
            style: TextStyle(
              backgroundColor: mark.color.color.withValues(alpha: .38),
              decoration: mark.note.isEmpty ? null : TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: widget.ink,
            ),
          ),
        );
      at = to;
    }
    return spans..add(TextSpan(text: text.substring(at, end)));
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.book.chapters[widget.page.chapter];
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => widget.onTap(
          _indexAt(d.globalPosition),
          d.localPosition.dx / constraints.maxWidth,
        ),
        onLongPressStart: (d) {
          final index = _indexAt(d.globalPosition);
          if (index != null) widget.onLongPress(index);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.settings.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.page.opensChapter)
                SizedBox(
                  height: chapterHeadingHeight,
                  child: _ChapterHeading(
                    number: widget.page.chapter + 1,
                    title: chapter.title,
                    ink: widget.ink,
                  ),
                ),
              RichText(
                key: _text,
                text: TextSpan(
                  style: widget.settings.textStyle.copyWith(color: widget.ink),
                  children: _spans(chapter.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterHeading extends StatelessWidget {
  const _ChapterHeading({
    required this.number,
    required this.title,
    required this.ink,
  });

  final int number;
  final String title;
  final Color ink;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Chapter $number',
        textScaler: TextScaler.noScaling,
        style: context.text.labelLarge?.copyWith(
          color: ink.withValues(alpha: .6),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: PageFont.serif.family,
          fontWeight: FontWeight.w700,
          fontSize: 27,
          height: 1.15,
          color: ink,
        ),
      ),
    ],
  );
}
