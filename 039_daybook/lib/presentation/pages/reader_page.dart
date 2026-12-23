import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';
import '../widgets/story_view.dart';

/// The diary as a book: a title page, then one entry per page, oldest first.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, this.journalId});

  /// Reads the whole diary when null.
  final String? journalId;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watchJournal(widget.journalId ?? '');
    final entries = newestFirst(
      context.watchEntries().where(
        (e) => widget.journalId == null || e.journalId == widget.journalId,
      ),
    ).reversed.toList();
    final last = entries.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _page == 0 ? '' : 'Page $_page of $last',
          style: context.text.labelLarge,
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: entries.isEmpty
          ? null
          : SafeArea(
              child: SizedBox(
                height: 56,
                child: Slider(
                  value: _page.clamp(0, last).toDouble(),
                  max: last.toDouble(),
                  divisions: last,
                  label: _page == 0
                      ? 'Cover'
                      : Fmt.date(entries[(_page - 1).clamp(0, last - 1)].date),
                  onChanged: (v) => _controller.jumpToPage(v.round()),
                ),
              ),
            ),
      body: PageView.builder(
        controller: _controller,
        itemCount: last + 1,
        onPageChanged: (i) => setState(() => _page = i),
        itemBuilder: (context, i) => i == 0
            ? _TitlePage(
                title: journal?.name ?? 'Everything',
                color: Color(journal?.color ?? 0xFF92400E),
                entries: entries,
              )
            : _BookPage(entry: entries[i - 1]),
      ),
    );
  }
}

class _TitlePage extends StatelessWidget {
  const _TitlePage({
    required this.title,
    required this.color,
    required this.entries,
  });

  final String title;
  final Color color;
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final author = context.watch<AccountCubit>().state.user?.name;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 8, 28, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(4),
            right: Radius.circular(16),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.displaySmall?.copyWith(color: Colors.white),
              ),
              if (author != null) ...[
                const SizedBox(height: 12),
                Text(
                  author,
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
              const Spacer(),
              Text(
                entries.isEmpty
                    ? 'No pages yet'
                    : '${Fmt.pattern('MMMM y', entries.first.date)} to '
                          '${Fmt.pattern('MMMM y', entries.last.date)}',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookPage extends StatelessWidget {
  const _BookPage({required this.entry});

  final DiaryEntry entry;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            longDate(entry.date),
            if (entry.place.isNotEmpty) entry.place,
          ].join('\n'),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Text(entry.title, style: context.text.headlineLarge),
        const SizedBox(height: 22),
        StoryView(entry.body),
      ],
    ),
  );
}
