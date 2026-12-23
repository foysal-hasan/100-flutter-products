import 'package:snapgrid/core/core.dart';

import 'creator.dart';
import 'photo.dart';
import 'post.dart';

class StoryFrame extends Equatable {
  const StoryFrame({required this.photo, required this.at, this.text = ''});

  static const lifetime = Duration(hours: 24);

  final Photo photo;
  final DateTime at;
  final String text;

  bool isLive(DateTime now) => now.difference(at) < lifetime;

  @override
  List<Object?> get props => [photo, at, text];
}

/// Everything one person added in the last day, or a kept highlight.
class Story extends Entity {
  const Story({
    required this.id,
    required this.authorId,
    required this.frames,
    this.isSeen = false,
    this.isLiked = false,
    this.audience = Audience.everyone,
    this.highlight = '',
    this.viewerIds = const [],
  });

  @override
  final String id;
  final String authorId;
  final List<StoryFrame> frames;
  final bool isSeen;
  final bool isLiked;
  final Audience audience;

  /// Title of a highlight on the profile; empty for a normal story.
  final String highlight;

  /// People who watched the signed-in user's story.
  final List<String> viewerIds;

  bool get isHighlight => highlight.isNotEmpty;

  /// Frames that can still be watched. Highlights never expire.
  List<StoryFrame> live(DateTime now) =>
      isHighlight ? frames : frames.where((f) => f.isLive(now)).toList();

  Story copyWith({
    List<StoryFrame>? frames,
    bool? isSeen,
    bool? isLiked,
    Audience? audience,
  }) => Story(
    id: id,
    authorId: authorId,
    frames: frames ?? this.frames,
    isSeen: isSeen ?? this.isSeen,
    isLiked: isLiked ?? this.isLiked,
    audience: audience ?? this.audience,
    highlight: highlight,
    viewerIds: viewerIds,
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    frames,
    isSeen,
    isLiked,
    audience,
    highlight,
    viewerIds,
  ];
}

/// Stories for the rail: own first, then unseen, then seen.
List<Story> railStories(
  Iterable<Story> stories,
  DateTime now, {
  required bool Function(String authorId) isHidden,
}) {
  int rank(Story s) => s.authorId == me ? 0 : (s.isSeen ? 2 : 1);
  return stories
      .where(
        (s) =>
            !s.isHighlight && s.live(now).isNotEmpty && !isHidden(s.authorId),
      )
      .toList()
    ..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : b.frames.last.at.compareTo(a.frames.last.at);
    });
}
