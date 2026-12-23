import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../../domain/script.dart';
import '../cubits/library_actions.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/comic_cover.dart';
import '../widgets/intro_art.dart';
import '../widgets/library_view.dart';
import '../widgets/finish_panel.dart';

/// Page-by-page reader. Saves the position on every turn and ends on a review
/// page after the last story page.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.ref});

  final IssueRef ref;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late int _page;
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    final record = context.read<CollectionCubit<ReadingRecord>>().byId(
      widget.ref.key,
    );
    _page = record == null || record.isFinished ? 0 : record.page;
    _controller = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    setState(() => _page = page);
    if (page < pagesPerIssue) {
      LibraryActions.of(context).turnTo(widget.ref, page);
    }
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final series = library.seriesOf(widget.ref.seriesId);
    if (series == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Issue not found',
        ),
      );
    }
    final prefs = context.watch<ReaderPrefsCubit>();
    final isMirrored = prefs.state.rightToLeft;
    return Scaffold(
      appBar: AppBar(
        title: Text('${series.title} #${widget.ref.issue}'),
        actions: [
          IconButton(
            tooltip: isMirrored ? 'Read left to right' : 'Read right to left',
            onPressed: () =>
                prefs.save(prefs.state.copyWith(rightToLeft: !isMirrored)),
            icon: Icon(
              isMirrored
                  ? Icons.format_textdirection_r_to_l_rounded
                  : Icons.format_textdirection_l_to_r_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                reverse: isMirrored,
                onPageChanged: _onPage,
                itemCount: pagesPerIssue + 1,
                itemBuilder: (_, page) {
                  if (page == pagesPerIssue) {
                    return FinishPanel(ref: widget.ref, library: library);
                  }
                  return InteractiveViewer(
                    maxScale: 3,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                      child: page == 0
                          ? ComicCover(series: series, issue: widget.ref.issue)
                          : _StoryPage(
                              series: series,
                              issue: widget.ref.issue,
                              page: page - 1,
                            ),
                    ),
                  );
                },
              ),
            ),
            _Scrubber(page: _page, isMirrored: isMirrored, onSelected: _go),
          ],
        ),
      ),
    );
  }
}

class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.page,
    required this.isMirrored,
    required this.onSelected,
  });

  final int page;
  final bool isMirrored;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: isMirrored ? TextDirection.rtl : TextDirection.ltr,
    child: Row(
      children: [
        IconButton(
          tooltip: 'Previous page',
          onPressed: page > 0 ? () => onSelected(page - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        for (var i = 0; i <= pagesPerIssue; i++)
          Expanded(
            child: InkWell(
              onTap: () => onSelected(i),
              child: SizedBox(
                height: 44,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      color: i <= page
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      i == 0
                          ? 'Cover'
                          : i == pagesPerIssue
                          ? 'End'
                          : '$i',
                      style: context.text.labelSmall?.copyWith(
                        color: i == page ? context.colors.primary : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        IconButton(
          tooltip: 'Next page',
          onPressed: page < pagesPerIssue ? () => onSelected(page + 1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}

/// Three-panel story page; odd pages mirror the layout.
class _StoryPage extends StatelessWidget {
  const _StoryPage({
    required this.series,
    required this.issue,
    required this.page,
  });

  final Series series;
  final int issue;
  final int page;

  @override
  Widget build(BuildContext context) {
    final isFlipped = page.isOdd;
    final row = Expanded(
      flex: 4,
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            flex: isFlipped ? 3 : 2,
            child: _ScriptPanel(
              series: series,
              issue: issue,
              page: page,
              index: isFlipped ? 0 : 1,
            ),
          ),
          Expanded(
            flex: isFlipped ? 2 : 3,
            child: _ScriptPanel(
              series: series,
              issue: issue,
              page: page,
              index: isFlipped ? 1 : 2,
            ),
          ),
        ],
      ),
    );
    final wide = Expanded(
      flex: 5,
      child: _ScriptPanel(
        series: series,
        issue: issue,
        page: page,
        index: isFlipped ? 2 : 0,
      ),
    );
    return Column(spacing: 8, children: isFlipped ? [row, wide] : [wide, row]);
  }
}

class _ScriptPanel extends StatelessWidget {
  const _ScriptPanel({
    required this.series,
    required this.issue,
    required this.page,
    required this.index,
  });

  final Series series;
  final int issue;
  final int page;
  final int index;

  @override
  Widget build(BuildContext context) => ComicPanel(
    color: Color(series.color),
    genre: series.genre,
    seed: series.artSeed + issue * 100 + page * 10 + index,
    line: scriptOf(series.genre, series.artSeed + issue)[page * 3 + index],
  );
}
