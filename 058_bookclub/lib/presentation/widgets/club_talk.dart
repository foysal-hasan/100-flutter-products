import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';
import '../../domain/reading_room.dart';
import '../cubits/settings_cubit.dart';
import '../room_scope.dart';
import 'post_tile.dart';

/// Discussion of the current book. Posts from beyond the reader's page stay
/// covered until the reader gets there or chooses to look.
class ClubTalk extends StatefulWidget {
  const ClubTalk({super.key, required this.club, required this.room});

  final Club club;
  final ReadingRoom room;

  @override
  State<ClubTalk> createState() => _ClubTalkState();
}

class _ClubTalkState extends State<ClubTalk> {
  final _input = TextEditingController();
  final _revealed = <String>{};
  ClubPost? _replyTo;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _post() {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    context.read<CollectionCubit<ClubPost>>().add(
      ClubPost(
        id: newId(),
        clubId: widget.club.id,
        bookId: widget.club.bookId,
        authorId: context.meId,
        body: body,
        page: widget.room.pageOf(widget.club.bookId),
        createdAt: DateTime.now(),
        parentId: _replyTo?.id,
      ),
    );
    _input.clear();
    FocusScope.of(context).unfocus();
    setState(() => _replyTo = null);
  }

  @override
  Widget build(BuildContext context) {
    final club = widget.club;
    final room = widget.room;
    final guard = context.select((SettingsCubit c) => c.state.spoilerGuard);
    final page = room.pageOf(club.bookId);
    final posts = room.talkOf(club)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    Widget tile(ClubPost p, {bool isReply = false}) => PostTile(
      key: ValueKey(p.id),
      post: p,
      room: room,
      isReply: isReply,
      isCovered:
          guard && p.isSpoilerFor(room.meId, page) && !_revealed.contains(p.id),
      onReveal: () => setState(() => _revealed.add(p.id)),
      onReply: club.joined && !isReply
          ? () => setState(() => _replyTo = p)
          : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (club.joined) ...[
          if (_replyTo != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Replying to ${context.nameOf(room, _replyTo!.authorId)}',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Cancel reply',
                  onPressed: () => setState(() => _replyTo = null),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
          TextField(
            controller: _input,
            minLines: 1,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Share a thought from page $page',
              suffixIcon: IconButton(
                tooltip: 'Post',
                onPressed: _post,
                icon: const Icon(Icons.send_rounded),
              ),
            ),
          ),
        ] else
          const Text('Join the club to take part.'),
        const SizedBox(height: Gap.lg),
        if (posts.isEmpty)
          const EmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Nobody has said a word',
            message: 'First impressions are welcome.',
          ),
        for (final p in posts) ...[
          tile(p),
          for (final r in room.talkOf(
            club,
            parentId: p.id,
          )..sort((a, b) => a.createdAt.compareTo(b.createdAt)))
            tile(r, isReply: true),
        ],
      ],
    );
  }
}
