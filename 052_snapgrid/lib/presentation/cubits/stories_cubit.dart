import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/photo.dart';
import '../../domain/post.dart';
import '../../domain/story.dart';

class StoriesCubit extends CollectionCubit<Story> {
  StoriesCubit(super.repository);

  void markSeen(Story story) {
    if (!story.isSeen) update(story.copyWith(isSeen: true));
  }

  void toggleLike(Story story) =>
      update(story.copyWith(isLiked: !story.isLiked));

  /// Adds a frame to today's story of the signed-in user, or starts one.
  Future<void> share(Photo photo, String text, Audience audience) {
    final now = DateTime.now();
    final frame = StoryFrame(photo: photo, at: now, text: text.trim());
    final current = items
        .where((s) => s.authorId == me && !s.isHighlight)
        .where((s) => s.live(now).isNotEmpty && s.audience == audience)
        .firstOrNull;
    return current == null
        ? add(
            Story(
              id: newId(),
              authorId: me,
              frames: [frame],
              audience: audience,
            ),
          )
        : update(current.copyWith(frames: [...current.live(now), frame]));
  }

  Future<void> keepAsHighlight(Story story, String title) => add(
    Story(
      id: newId(),
      authorId: me,
      frames: story.frames,
      highlight: title.trim(),
      isSeen: true,
    ),
  );
}
