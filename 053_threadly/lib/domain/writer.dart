import 'package:threadly/core/core.dart';

/// Identifier of the signed-in user in every collection.
const me = 'me';

class Writer extends Entity {
  const Writer({
    required this.id,
    required this.name,
    required this.handle,
    this.bio = '',
    this.link = '',
    this.isFollowed = false,
    this.followsMeSince,
    this.followers = 0,
    this.joinedAt,
  });

  @override
  final String id;
  final String name;
  final String handle;
  final String bio;
  final String link;
  final bool isFollowed;

  /// When this person followed the signed-in user; null when they do not.
  final DateTime? followsMeSince;

  /// Followers other than the signed-in user.
  final int followers;
  final DateTime? joinedAt;

  int get followerCount => followers + (isFollowed ? 1 : 0);

  bool matches(String query) {
    final q = query.trim().toLowerCase().replaceFirst('@', '');
    return name.toLowerCase().contains(q) || handle.contains(q);
  }

  Writer toggleFollow() => _copy(isFollowed: !isFollowed);

  /// Ends the relationship in both directions.
  Writer severed() => Writer(
    id: id,
    name: name,
    handle: handle,
    bio: bio,
    link: link,
    followers: followers,
    joinedAt: joinedAt,
  );

  Writer withProfile({
    required String handle,
    required String bio,
    required String link,
  }) => _copy(handle: handle, bio: bio, link: link);

  Writer _copy({String? handle, String? bio, String? link, bool? isFollowed}) =>
      Writer(
        id: id,
        name: name,
        handle: handle ?? this.handle,
        bio: bio ?? this.bio,
        link: link ?? this.link,
        isFollowed: isFollowed ?? this.isFollowed,
        followsMeSince: followsMeSince,
        followers: followers,
        joinedAt: joinedAt,
      );

  @override
  List<Object?> get props => [
    id,
    name,
    handle,
    bio,
    link,
    isFollowed,
    followsMeSince,
    followers,
    joinedAt,
  ];
}

String? validateHandle(String? value, Iterable<Writer> writers) {
  final handle = (value ?? '').trim();
  if (!RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(handle)) {
    return '3 to 20 lowercase letters, numbers or underscores';
  }
  if (writers.any((w) => w.id != me && w.handle == handle)) {
    return 'This username is taken';
  }
  return null;
}
