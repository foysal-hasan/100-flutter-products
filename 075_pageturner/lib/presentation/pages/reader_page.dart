import 'dart:async';

import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../../domain/progress.dart';
import '../../domain/text_tools.dart';
import '../library_context.dart';
import '../reader/end_page.dart';
import '../reader/page_view_text.dart';
import '../reader/paginator.dart';
import '../reader/reader_bars.dart';
import '../reader/reading_timer.dart';
import '../widgets/passage_sheet.dart';

/// Full-screen reader. Pages are measured for the current screen and font, and
/// the position is kept as a place in the text, so it survives both changing.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.bookId, this.openAt});

  final String bookId;

  /// Overrides the saved position.
  final Locator? openAt;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late final ReadingTimer _timer = ReadingTimer(context.store<ReadingDay>());
  late final AppLifecycleListener _lifecycle;
  late Locator _at;
  PageController? _controller;
  List<PageSlice> _pages = const [];
  (Size, TextStyle)? _layout;
  int _index = 0;
  bool _showsBars = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _timer.pause,
      onResume: _timer.resume,
    );
    _at =
        widget.openAt ??
        context.store<ReadingProgress>().byId(widget.bookId)?.position ??
        Locator.start;
  }

  @override
  void dispose() {
    // Listeners cannot rebuild while the tree is being taken down.
    scheduleMicrotask(_timer.commit);
    _lifecycle.dispose();
    _controller?.dispose();
    super.dispose();
  }

  /// Measures pages again when the screen or the type changed.
  void _paginate(Book book, Size size, TextStyle style) {
    if (_layout == (size, style)) return;
    _layout = (size, style);
    _pages = paginate(book, size: size, style: style);
    _index = pageOf(_pages, _at);
    final old = _controller;
    _controller = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old?.dispose();
      if (mounted) _opened(book, _index);
    });
  }

  void _opened(Book book, int index) {
    final now = DateTime.now();
    final saved =
        context.store<ReadingProgress>().byId(book.id) ??
        ReadingProgress(id: book.id);
    setState(() => _index = index);
    if (index == _pages.length) {
      _timer.commit();
      context.saveProgress(saved.finished(book, now));
      return;
    }
    final page = _pages[index];
    // A resized page may contain the old position without starting at it.
    if (pageOf(_pages, _at) != index) _at = page.at;
    _timer.show(
      page,
      countWords(
        book.chapters[page.chapter].text.substring(page.start, page.end),
      ),
    );
    context.saveProgress(saved.movedTo(_at, now));
  }

  void _turn(int by) {
    final target = _index + by;
    if (target < 0 || target > _pages.length) return;
    _controller?.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _jump(Locator at) {
    _at = at;
    _controller?.jumpToPage(pageOf(_pages, at));
  }

  void _onTap(Book book, List<Highlight> marks, int? index, double side) {
    final page = _pages[_index];
    final mark = index == null
        ? null
        : marks
              .where(
                (h) =>
                    h.chapter == page.chapter &&
                    h.start <= index &&
                    index < h.end,
              )
              .firstOrNull;
    if (mark != null) {
      context.sheet<void>((_) => PassageSheet(book: book, existing: mark));
    } else if (side < .28) {
      _turn(-1);
    } else if (side > .72) {
      _turn(1);
    } else {
      setState(() => _showsBars = !_showsBars);
    }
  }

  void _onLongPress(Book book, int index) {
    final chapter = _pages[_index].chapter;
    final text = book.chapters[chapter].text;
    context.sheet<void>(
      (_) => PassageSheet(
        book: book,
        chapter: chapter,
        range: sentenceAt(text, index),
        word: wordAt(text, index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(widget.bookId);
    if (book == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'Book unavailable',
        ),
      );
    }
    final settings = context.settings;
    final theme = settings.themeAt(DateTime.now());
    final marks = context.highlightsOf(book.id);
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: theme.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final inset = EdgeInsets.fromLTRB(
            0,
            padding.top + ReaderBars.topHeight,
            0,
            padding.bottom + ReaderBars.bottomHeight,
          );
          _paginate(
            book,
            Size(
              constraints.maxWidth - settings.margin * 2,
              constraints.maxHeight - inset.vertical,
            ),
            settings.textStyle,
          );
          return Stack(
            children: [
              PageView.builder(
                key: ValueKey(_layout),
                controller: _controller,
                onPageChanged: (i) => _opened(book, i),
                itemCount: _pages.length + 1,
                itemBuilder: (context, i) => Padding(
                  padding: inset,
                  child: i == _pages.length
                      ? EndPage(book: book, theme: theme)
                      : PageText(
                          book: book,
                          page: _pages[i],
                          settings: settings,
                          ink: theme.ink,
                          highlights: marks,
                          onTap: (index, side) =>
                              _onTap(book, marks, index, side),
                          onLongPress: (index) => _onLongPress(book, index),
                        ),
                ),
              ),
              if (_index < _pages.length)
                ReaderBars(
                  book: book,
                  pages: _pages,
                  index: _index,
                  theme: theme,
                  isExpanded: _showsBars,
                  onJump: _jump,
                )
              else
                Align(
                  alignment: Alignment.topLeft,
                  child: SafeArea(
                    child: BackButton(
                      color: theme.ink,
                      onPressed: () => context.pop<void>(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
