import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../pages/book_search_page.dart';
import '../pages/contents_page.dart';
import '../widgets/page_style_sheet.dart';
import 'paginator.dart';

/// Controls above and below the page. Collapsed, only the page number and the
/// time left remain.
class ReaderBars extends StatelessWidget {
  const ReaderBars({
    super.key,
    required this.book,
    required this.pages,
    required this.index,
    required this.theme,
    required this.isExpanded,
    required this.onJump,
  });

  static const topHeight = 58.0;
  static const bottomHeight = 92.0;

  final Book book;
  final List<PageSlice> pages;
  final int index;
  final PageTheme theme;
  final bool isExpanded;
  final ValueChanged<Locator> onJump;

  @override
  Widget build(BuildContext context) {
    final page = pages[index];
    final chapter = book.chapters[page.chapter];
    final left = minutesFor(
      book.wordsAfter(page.at, inChapter: true),
      context.speed,
    );
    final caption = context.text.labelMedium?.copyWith(
      color: theme.ink.withValues(alpha: .68),
    );
    return SafeArea(
      child: Column(
        children: [
          AnimatedOpacity(
            opacity: isExpanded ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: IgnorePointer(
              ignoring: !isExpanded,
              child: SizedBox(
                height: topHeight,
                child: _TopBar(
                  book: book,
                  page: page,
                  ink: theme.ink,
                  onJump: onJump,
                ),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            height: bottomHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isExpanded)
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: theme.ink,
                      inactiveTrackColor: theme.ink.withValues(alpha: .22),
                      thumbColor: theme.ink,
                      trackHeight: 3,
                    ),
                    child: Slider(
                      max: (pages.length - 1).toDouble().clamp(1, 1e6),
                      value: index.toDouble(),
                      label: chapter.title,
                      semanticFormatterCallback: (v) => 'Page ${v.round() + 1}',
                      onChanged: (v) => onJump(pages[v.round()].at),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 26, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Page ${index + 1} of ${pages.length}',
                          style: caption,
                        ),
                      ),
                      Text(
                        left <= 1
                            ? 'Last minute of this chapter'
                            : '$left min left in chapter',
                        style: caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.book,
    required this.page,
    required this.ink,
    required this.onJump,
  });

  final Book book;
  final PageSlice page;
  final Color ink;
  final ValueChanged<Locator> onJump;

  Future<void> _open(BuildContext context, Widget destination) async {
    final at = await context.push<Locator>(destination);
    if (at != null) onJump(at);
  }

  @override
  Widget build(BuildContext context) {
    final mark = context
        .all<Bookmark>()
        .where(
          (b) =>
              b.bookId == book.id &&
              b.at.chapter == page.chapter &&
              b.at.offset >= page.start &&
              b.at.offset < page.end,
        )
        .firstOrNull;
    return IconTheme(
      data: IconThemeData(color: ink),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close book',
            color: ink,
            onPressed: () => context.pop<void>(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall?.copyWith(color: ink),
            ),
          ),
          IconButton(
            tooltip: 'Contents',
            color: ink,
            onPressed: () => _open(
              context,
              ContentsPage(bookId: book.id, current: page.chapter),
            ),
            icon: const Icon(Icons.format_list_bulleted_rounded),
          ),
          IconButton(
            tooltip: 'Search in book',
            color: ink,
            onPressed: () => _open(context, BookSearchPage(bookId: book.id)),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Page style',
            color: ink,
            onPressed: () => context.sheet<void>((_) => const PageStyleSheet()),
            icon: const Icon(Icons.text_fields_rounded),
          ),
          IconButton(
            tooltip: mark == null ? 'Bookmark page' : 'Remove bookmark',
            color: ink,
            onPressed: () => mark == null
                ? context.store<Bookmark>().add(
                    Bookmark(
                      id: newId(),
                      bookId: book.id,
                      at: page.at,
                      createdAt: DateTime.now(),
                    ),
                  )
                : context.store<Bookmark>().remove(mark.id),
            icon: Icon(
              mark == null
                  ? Icons.bookmark_outline_rounded
                  : Icons.bookmark_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
