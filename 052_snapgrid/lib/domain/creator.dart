import 'package:snapgrid/core/core.dart';

/// Identifier of the signed-in user in every collection.
const me = 'me';

enum FollowState { none, requested, following }

class Creator extends Entity {
  const Creator({
    required this.id,
    required this.name,
    required this.handle,
    this.bio = '',
    this.home = '',
    this.follow = FollowState.none,
    this.followsMeSince,
    this.followers = 0,
    this.isPrivate = false,
    this.isCloseFriend = false,
  });

  @override
  final String id;
  final String name;
  final String handle;
  final String bio;
  final String home;
  final FollowState follow;

  /// When this person followed the signed-in user; null when they do not.
  final DateTime? followsMeSince;

  /// Followers other than the signed-in user.
  final int followers;
  final bool isPrivate;

  /// Sees posts and stories shared with close friends.
  final bool isCloseFriend;

  bool get isFollowed => follow == FollowState.following;
  int get followerCount => followers + (isFollowed ? 1 : 0);

  /// Whether the signed-in user may see their posts.
  bool get isVisible => id == me || !isPrivate || isFollowed;

  bool matches(String query) {
    final q = query.trim().toLowerCase().replaceFirst('@', '');
    return name.toLowerCase().contains(q) || handle.contains(q);
  }

  /// Follows, asks a private account, or undoes either.
  Creator toggleFollow() => follow == FollowState.none
      ? _with(follow: isPrivate ? FollowState.requested : FollowState.following)
      : _with(follow: FollowState.none, isCloseFriend: false);

  /// Ends the relationship in both directions.
  Creator severed() => Creator(
    id: id,
    name: name,
    handle: handle,
    bio: bio,
    home: home,
    followers: followers,
    isPrivate: isPrivate,
  );

  Creator toggleCloseFriend() => _with(isCloseFriend: !isCloseFriend);

  Creator withProfile({
    required String handle,
    required String bio,
    required String home,
    required bool isPrivate,
  }) => Creator(
    id: id,
    name: name,
    handle: handle,
    bio: bio,
    home: home,
    follow: follow,
    followsMeSince: followsMeSince,
    followers: followers,
    isPrivate: isPrivate,
    isCloseFriend: isCloseFriend,
  );

  Creator _with({FollowState? follow, bool? isCloseFriend}) => Creator(
    id: id,
    name: name,
    handle: handle,
    bio: bio,
    home: home,
    follow: follow ?? this.follow,
    followsMeSince: followsMeSince,
    followers: followers,
    isPrivate: isPrivate,
    isCloseFriend: isCloseFriend ?? this.isCloseFriend,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    handle,
    bio,
    home,
    follow,
    followsMeSince,
    followers,
    isPrivate,
    isCloseFriend,
  ];
}

/// Checks a username for the signed-in user's profile.
String? validateHandle(String? value, Iterable<Creator> creators) {
  final handle = (value ?? '').trim();
  if (!RegExp(r'^[a-z0-9._]{3,24}$').hasMatch(handle)) {
    return '3 to 24 lowercase letters, numbers, dots or underscores';
  }
  if (creators.any((c) => c.id != me && c.handle == handle)) {
    return 'This username is taken';
  }
  return null;
}
