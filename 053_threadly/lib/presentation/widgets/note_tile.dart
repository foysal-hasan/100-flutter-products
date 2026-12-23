import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../../domain/writer.dart';
import '../cubits/reading_cubit.dart';
import '../pages/thread_page.dart';
import '../pages/writer_page.dart';
import 'ballot_view.dart';
import 'lookups.dart';
import 'note_actions.dart';
import 'note_body.dart';
import 'note_menu.dart';
import 'quote_card.dart';

/// Hairline-separated note. Rails join it to its neighbours in a thread.
class NoteTile extends StatelessWidget {
  const NoteTile({
    super.key,
    required this.note,
    required this.replyCount,
    this.repostedBy,
    this.railAbove = false,
    this.railBelow = false,
    this.label,
  });

  final Note note;
  final int replyCount;
  final String? repostedBy;
  final bool railAbove;
  final bool railBelow;

  /// Small line above the author, such as "Pinned".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    final header = repostedBy != null
        ? '${repostedBy == me ? 'You' : context.nameOf(repostedBy!)} reposted'
        : label;
    return InkWell(
      onTap: () => context.push<void>(ThreadPage(id: note.id)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: railBelow
              ? null
              : Border(
                  bottom: BorderSide(color: context.colors.outlineVariant),
                ),
        ),
        child: CustomPaint(
          painter: _RailPainter(
            color: context.colors.outlineVariant,
            above: railAbove,
            below: railBelow,
            avatarTop: header == null ? 14 : 38,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (header != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 54, bottom: 6),
                    child: Row(
                      spacing: 6,
                      children: [
                        Icon(
                          repostedBy != null
                              ? Icons.repeat_rounded
                              : Icons.push_pin_outlined,
                          size: 14,
                          color: muted,
                        ),
                        Text(
                          header,
                          style: context.text.labelMedium?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WriterAvatar(note.authorId),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Byline(note),
                          const SizedBox(height: 3),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: NoteContent(note),
                          ),
                          NoteActions(note: note, replyCount: replyCount),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WriterAvatar extends StatelessWidget {
  const WriterAvatar(this.id, {super.key, this.size = 42});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: id == me ? null : () => context.push<void>(WriterPage(id: id)),
    child: Avatar(context.nameOf(id), size: size),
  );
}

class _Byline extends StatelessWidget {
  const _Byline(this.note);

  final Note note;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            text: context.nameOf(note.authorId),
            style: context.text.titleSmall,
            children: [
              TextSpan(
                text:
                    '  @${context.handleOf(note.authorId)}  ·  '
                    '${shortAge(note.postedAt)}'
                    '${note.isEdited ? '  ·  edited' : ''}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      SizedBox.square(
        dimension: 32,
        child: IconButton(
          tooltip: 'Note options',
          padding: EdgeInsets.zero,
          iconSize: 19,
          color: context.colors.onSurfaceVariant,
          onPressed: () => showNoteMenu(context, note),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ),
    ],
  );
}

/// Text, poll and quoted note, behind a cover when it carries a warning.
class NoteContent extends StatefulWidget {
  const NoteContent(this.note, {super.key, this.style});

  final Note note;
  final TextStyle? style;

  @override
  State<NoteContent> createState() => _NoteContentState();
}

class _NoteContentState extends State<NoteContent> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    final covers = context.select((ReadingCubit c) => c.state.coversWarnings);
    if (note.warning.isNotEmpty && covers && !_isOpen) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(child: Text(note.warning, style: context.text.bodyMedium)),
            TextButton(
              onPressed: () => setState(() => _isOpen = true),
              child: const Text('Show'),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NoteBody(note.body, style: widget.style),
        if (note.ballot != null) BallotView(note),
        if (note.quoteId case final id?) QuoteCard(id),
      ],
    );
  }
}

/// Vertical line through the avatars of connected notes.
class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.color,
    required this.above,
    required this.below,
    required this.avatarTop,
  });

  final Color color;
  final bool above;
  final bool below;
  final double avatarTop;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const x = 16.0 + 21;
    if (above) {
      canvas.drawLine(const Offset(x, 0), Offset(x, avatarTop - 5), paint);
    }
    if (below) {
      canvas.drawLine(Offset(x, avatarTop + 47), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.color != color || old.above != above || old.below != below;
}
