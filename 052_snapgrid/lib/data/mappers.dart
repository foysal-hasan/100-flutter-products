import 'package:snapgrid/core/core.dart';

import '../domain/album.dart';
import '../domain/creator.dart';
import '../domain/photo.dart';
import '../domain/post.dart';
import '../domain/story.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<Json> _list(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<Json>();

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

double _double(Object? value) => (value as num? ?? 0).toDouble();

Photo photoFromJson(Json json) {
  final look = json['look'] as Json? ?? const {};
  return Photo(
    scene: Scene.values.byName(json['scene'] as String),
    light: Light.values.byName(json['light'] as String),
    seed: json['seed'] as int? ?? 0,
    look: Look(
      exposure: _double(look['exposure']),
      contrast: _double(look['contrast']),
      saturation: _double(look['saturation']),
      warmth: _double(look['warmth']),
      vignette: _double(look['vignette']),
    ),
  );
}

Json photoToJson(Photo p) => {
  'scene': p.scene.name,
  'light': p.light.name,
  'seed': p.seed,
  'look': {
    'exposure': p.look.exposure,
    'contrast': p.look.contrast,
    'saturation': p.look.saturation,
    'warmth': p.look.warmth,
    'vignette': p.look.vignette,
  },
};

Creator creatorFromJson(Json json) => Creator(
  id: json['id'] as String,
  name: json['name'] as String,
  handle: json['handle'] as String,
  bio: json['bio'] as String? ?? '',
  home: json['home'] as String? ?? '',
  follow: FollowState.values.byName(json['follow'] as String? ?? 'none'),
  followsMeSince: _date(json['followsMeSince']),
  followers: json['followers'] as int? ?? 0,
  isPrivate: json['isPrivate'] as bool? ?? false,
  isCloseFriend: json['isCloseFriend'] as bool? ?? false,
);

Json creatorToJson(Creator c) => {
  'id': c.id,
  'name': c.name,
  'handle': c.handle,
  'bio': c.bio,
  'home': c.home,
  'follow': c.follow.name,
  'followsMeSince': c.followsMeSince?.toIso8601String(),
  'followers': c.followers,
  'isPrivate': c.isPrivate,
  'isCloseFriend': c.isCloseFriend,
};

Comment _commentFromJson(Json json) => Comment(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  text: json['text'] as String,
  at: DateTime.parse(json['at'] as String),
  replyToId: json['replyToId'] as String?,
  likes: json['likes'] as int? ?? 0,
  isLiked: json['isLiked'] as bool? ?? false,
);

Json _commentToJson(Comment c) => {
  'id': c.id,
  'authorId': c.authorId,
  'text': c.text,
  'at': c.at.toIso8601String(),
  'replyToId': c.replyToId,
  'likes': c.likes,
  'isLiked': c.isLiked,
};

Post postFromJson(Json json) => Post(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  photos: _list(json['photos']).map(photoFromJson).toList(),
  postedAt: DateTime.parse(json['postedAt'] as String),
  caption: json['caption'] as String? ?? '',
  place: json['place'] as String? ?? '',
  altText: json['altText'] as String? ?? '',
  audience: Audience.values.byName(json['audience'] as String? ?? 'everyone'),
  likes: json['likes'] as int? ?? 0,
  isLiked: json['isLiked'] as bool? ?? false,
  recentLikes: [
    for (final like in _list(json['recentLikes']))
      Like(by: like['by'] as String, at: DateTime.parse(like['at'] as String)),
  ],
  comments: _list(json['comments']).map(_commentFromJson).toList(),
  commentsOff: json['commentsOff'] as bool? ?? false,
  isArchived: json['isArchived'] as bool? ?? false,
  isPinned: json['isPinned'] as bool? ?? false,
  editedAt: _date(json['editedAt']),
);

Json postToJson(Post p) => {
  'id': p.id,
  'authorId': p.authorId,
  'photos': p.photos.map(photoToJson).toList(),
  'postedAt': p.postedAt.toIso8601String(),
  'caption': p.caption,
  'place': p.place,
  'altText': p.altText,
  'audience': p.audience.name,
  'likes': p.likes,
  'isLiked': p.isLiked,
  'recentLikes': [
    for (final like in p.recentLikes)
      {'by': like.by, 'at': like.at.toIso8601String()},
  ],
  'comments': p.comments.map(_commentToJson).toList(),
  'commentsOff': p.commentsOff,
  'isArchived': p.isArchived,
  'isPinned': p.isPinned,
  'editedAt': p.editedAt?.toIso8601String(),
};

Story storyFromJson(Json json) => Story(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  frames: [
    for (final frame in _list(json['frames']))
      StoryFrame(
        photo: photoFromJson(frame['photo'] as Json),
        at: DateTime.parse(frame['at'] as String),
        text: frame['text'] as String? ?? '',
      ),
  ],
  isSeen: json['isSeen'] as bool? ?? false,
  isLiked: json['isLiked'] as bool? ?? false,
  audience: Audience.values.byName(json['audience'] as String? ?? 'everyone'),
  highlight: json['highlight'] as String? ?? '',
  viewerIds: _strings(json['viewerIds']),
);

Json storyToJson(Story s) => {
  'id': s.id,
  'authorId': s.authorId,
  'frames': [
    for (final f in s.frames)
      {
        'photo': photoToJson(f.photo),
        'at': f.at.toIso8601String(),
        'text': f.text,
      },
  ],
  'isSeen': s.isSeen,
  'isLiked': s.isLiked,
  'audience': s.audience.name,
  'highlight': s.highlight,
  'viewerIds': s.viewerIds,
};

Album albumFromJson(Json json) => Album(
  id: json['id'] as String,
  name: json['name'] as String,
  postIds: _strings(json['postIds']),
);

Json albumToJson(Album a) => {'id': a.id, 'name': a.name, 'postIds': a.postIds};
