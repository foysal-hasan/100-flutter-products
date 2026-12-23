import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../pages/reader_page.dart';
import 'comic_cover.dart';
import 'ink.dart';

/// End of an issue: rate it, leave a note and go to the next one.
class FinishPanel extends StatefulWidget {
  const FinishPanel({super.key, required this.ref, required this.library});

  final IssueRef ref;
  final Library library;

  @override
  State<FinishPanel> createState() => _FinishPanelState();
}

class _FinishPanelState extends State<FinishPanel> {
  late final _note = TextEditingController(
    text: widget.library.recordOf(widget.ref)?.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _saveNote() {
    final rating = widget.library.recordOf(widget.ref)?.rating ?? 0;
    LibraryActions.of(context).review(widget.ref, rating, _note.text);
    FocusScope.of(context).unfocus();
    context.toast('Review saved');
  }

  /// The next issue in a list being followed, else the next in the series.
  (IssueRef, String)? _next() {
    final now = DateTime.now();
    for (final list in widget.library.lists) {
      final at = list.issues.indexOf(widget.ref);
      if (at < 0 || at == list.issues.length - 1) continue;
      final next = widget.library.nextInList(list, now);
      if (next != null) return (next, 'Next in ${list.name}');
    }
    final next = IssueRef(widget.ref.seriesId, widget.ref.issue + 1);
    return widget.library.isPublished(next, now)
        ? (next, 'Next in this series')
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.library.recordOf(widget.ref);
    final next = _next();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 20),
      children: [
        Text('The end', style: context.text.displaySmall),
        Text(
          'Issue #${widget.ref.issue} is in your reading log.',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        InkPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How was it?', style: context.text.titleMedium),
              const SizedBox(height: 8),
              RatingStars(
                (record?.rating ?? 0).toDouble(),
                size: 38,
                onChanged: (stars) => LibraryActions.of(
                  context,
                ).review(widget.ref, stars, _note.text),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'A line for future you',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _saveNote,
                  child: const Text('Save note'),
                ),
              ),
            ],
          ),
        ),
        if (next != null) ...[
          CaptionHeader(next.$2),
          InkPanel(
            onTap: () => Navigator.of(context).pushReplacement<void, void>(
              MaterialPageRoute(builder: (_) => ReaderPage(ref: next.$1)),
            ),
            child: IssueRow(
              series: widget.library.seriesOf(next.$1.seriesId)!,
              issue: next.$1.issue,
              subtitle: 'Start reading',
              trailing: const Icon(Icons.arrow_forward_rounded),
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Text(
              'You are caught up with this series.',
              style: context.text.titleMedium,
            ),
          ),
      ],
    );
  }
}
