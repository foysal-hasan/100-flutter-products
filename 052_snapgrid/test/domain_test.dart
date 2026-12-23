import 'package:snapgrid/domain/activity.dart';
import 'package:snapgrid/domain/album.dart';
import 'package:snapgrid/domain/creator.dart';
import 'package:snapgrid/domain/feed.dart';
import 'package:snapgrid/domain/insights.dart';
import 'package:snapgrid/domain/photo.dart';
import 'package:snapgrid/domain/post.dart';
import 'package:snapgrid/domain/story.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 5, 20, 12);
const photo = Photo(scene: Scene.ocean, light: Light.day);

Post post(
  String id, {
  String author = 'ann',
  String caption = '',
  int hoursAgo = 1,
  int likes = 0,
  List<Comment> comments = const [],
  List<Like> recentLikes = const [],
  bool isArchived = false,
  bool isPinned = false,
}) => Post(
  id: id,
  authorId: author,
  photos: const [photo],
  caption: caption,
  postedAt: now.subtract(Duration(hours: hoursAgo)),
  likes: likes,
  comments: comments,
  recentLikes: recentLikes,
  isArchived: isArchived,
  isPinned: isPinned,
);

Comment comment(String id, String author, {String text = 'Hi', String? to}) =>
    Comment(id: id, authorId: author, text: text, at: now, replyToId: to);

Creator creator(
  String id, {
  FollowState follow = FollowState.none,
  bool isPrivate = false,
  DateTime? followsMeSince,
}) => Creator(
  id: id,
  name: id,
  handle: id,
  follow: follow,
  isPrivate: isPrivate,
  followsMeSince: followsMeSince,
  followers: 10,
);

bool nobody(String id) => false;

void main() {
  group('feed rules', () {
    final rules = FeedRules(
      creators: [
        creator('ann', follow: FollowState.following),
        creator('bo'),
        creator('cy', isPrivate: true),
        creator('di', follow: FollowState.following),
      ],
      isBlocked: (id) => id == 'di',
      isMuted: nobody,
      followedTags: {'sea'},
    );

    test('holds followed people, followed tags and own posts', () {
      final feed = rules.feed([
        post('1', hoursAgo: 3),
        post('2', author: 'bo', caption: 'At the #Sea', hoursAgo: 2),
        post('3', author: 'bo'),
        post('4', author: me, hoursAgo: 1),
        post('5', author: 'di'),
      ]);
      expect(feed.map((p) => p.id), ['4', '2', '1']);
    });

    test('private and archived posts are never suggested', () {
      final found = rules.suggestions([
        post('1', author: 'bo', likes: 1),
        post('2', author: 'cy'),
        post('3', author: 'bo', isArchived: true),
        post('4', author: 'bo', likes: 9),
      ]);
      expect(found.map((p) => p.id), ['4', '1']);
    });
  });

  group('following', () {
    test('a private account has to accept first', () {
      final asked = creator('cy', isPrivate: true).toggleFollow();
      expect(asked.follow, FollowState.requested);
      expect(asked.isVisible, isFalse);
      expect(asked.followerCount, 10);
      expect(asked.toggleFollow().follow, FollowState.none);
    });

    test('unfollowing removes someone from close friends', () {
      final friend = creator(
        'ann',
        follow: FollowState.following,
      ).toggleCloseFriend();
      expect(friend.followerCount, 11);
      expect(friend.toggleFollow().isCloseFriend, isFalse);
    });

    test('blocking ends the follow both ways', () {
      final gone = creator(
        'ann',
        follow: FollowState.following,
        followsMeSince: now,
      ).severed();
      expect(gone.follow, FollowState.none);
      expect(gone.followsMeSince, isNull);
    });
  });

  group('comments', () {
    test('threads stay two levels deep', () {
      final thread = post('1')
          .withComment(comment('a', 'ann'))
          .withComment(comment('b', 'bo', to: 'a'))
          .withComment(comment('c', me, to: 'b'));
      expect(thread.comments.last.replyToId, 'a');
      expect(thread.withoutComment('a').comments, isEmpty);
    });

    test('closed comments cannot be added to', () {
      final closed = post('1').copyWith(commentsOff: true);
      expect(closed.withComment(comment('a', me)).comments, isEmpty);
    });

    test('delete own comments anywhere and any on own posts', () {
      expect(post('1').canDeleteComment(comment('a', 'bo')), isFalse);
      expect(post('1').canDeleteComment(comment('a', me)), isTrue);
      expect(
        post('1', author: me).canDeleteComment(comment('a', 'bo')),
        isTrue,
      );
    });

    test('hidden words match whole words only', () {
      final comments = [
        comment('a', 'ann', text: 'Great PROMO here'),
        comment('b', 'ann', text: 'What a promotion'),
        comment('c', me, text: 'promo'),
      ];
      expect(withoutHiddenWords(comments, 'promo, ').map((c) => c.id), [
        'b',
        'c',
      ]);
      expect(withoutHiddenWords(comments, '').length, 3);
    });
  });

  group('photos', () {
    test('a neutral look changes nothing', () {
      expect(
        const Look().matrix,
        [
          1, 0, 0, 0, 0, //
          0, 1, 0, 0, 0,
          0, 0, 1, 0, 0,
          0, 0, 0, 1, 0,
        ].map((v) => closeTo(v, 1e-9)),
      );
    });

    test('full desaturation gives equal rows', () {
      final m = const Look(saturation: -1).matrix;
      expect(m[0], closeTo(m[5], 1e-9));
      expect(m[1], closeTo(m[11], 1e-9));
    });
  });

  group('stories', () {
    Story story(
      String author,
      int hoursAgo, {
      bool seen = false,
      String h = '',
    }) => Story(
      id: author,
      authorId: author,
      isSeen: seen,
      highlight: h,
      frames: [
        StoryFrame(
          photo: photo,
          at: now.subtract(Duration(hours: hoursAgo)),
        ),
      ],
    );

    test('expire after 24 hours unless highlighted', () {
      expect(story('ann', 24).live(now), isEmpty);
      expect(story('ann', 23).live(now), hasLength(1));
      expect(story('ann', 900, h: 'Trip').live(now), hasLength(1));
    });

    test('own story first, then unseen, then seen', () {
      final rail = railStories(
        [
          story('ann', 1, seen: true),
          story('bo', 5),
          story(me, 9),
          story('cy', 2),
          story('di', 1),
        ],
        now,
        isHidden: (id) => id == 'di',
      );
      expect(rail.map((s) => s.authorId), [me, 'cy', 'bo', 'ann']);
    });
  });

  test('albums toggle and need unique names', () {
    const album = Album(id: '1', name: 'Trip', postIds: ['a']);
    expect(album.toggle('b').postIds, ['b', 'a']);
    expect(album.toggle('a').postIds, isEmpty);
    expect(validateAlbumName('trip ', [album]), isNotNull);
    expect(validateAlbumName('Trip', [album], id: '1'), isNull);
  });

  test('activity groups likes and skips blocked people', () {
    final items = buildActivity(
      posts: [
        post(
          '1',
          author: me,
          recentLikes: [
            Like(by: 'bo', at: now),
            Like(by: 'ann', at: now.add(const Duration(minutes: 1))),
            Like(by: 'di', at: now),
          ],
          comments: [comment('a', 'ann'), comment('b', 'di')],
        ),
        post(
          '2',
          comments: [
            comment('c', me),
            comment('d', 'ann', to: 'c'),
            comment('e', 'bo', text: 'Ask @alex about it'),
            comment('f', 'bo', text: 'Ask @alexa about it'),
          ],
        ),
      ],
      creators: [creator('bo', followsMeSince: now)],
      handle: 'alex',
      isBlocked: (id) => id == 'di',
    );
    expect(items.first.actorIds, ['ann', 'bo']);
    expect(items.map((i) => i.kind).toSet(), ActivityKind.values.toSet());
    expect(items, hasLength(5));
  });

  group('insights', () {
    test('count only the chosen period', () {
      final data = Insights.of(
        posts: [
          post('1', author: me, likes: 30, caption: '#sea'),
          post('2', author: me, likes: 10, caption: '#sea #sky', hoursAgo: 24),
          post('3', author: me, likes: 99, hoursAgo: 24 * 8),
          post('4', likes: 50),
          post('5', author: me, likes: 70, isArchived: true),
        ],
        creators: [creator('bo', followsMeSince: now)],
        followers: 10,
        days: 7,
        now: now,
      );
      expect((data.posts, data.likes, data.newFollowers), (2, 40, 1));
      expect(data.engagement, 2);
      expect(data.top.first.id, '1');
      expect(data.tags.map((t) => t.$1), ['sea', 'sky']);
      expect(data.bestWeekday, now.weekday - 1);
    });

    test('an empty period has no best day', () {
      final data = Insights.of(
        posts: const [],
        creators: const [],
        followers: 0,
        days: 7,
        now: now,
      );
      expect(data.bestWeekday, isNull);
      expect(data.engagement, 0);
    });
  });

  test('pinned posts lead the profile, tags are ranked by use', () {
    expect(
      profileOrder([
        post('1'),
        post('2', isPinned: true, hoursAgo: 90),
      ]).first.id,
      '2',
    );
    expect(
      trendingTags([post('1', caption: '#b #a'), post('2', caption: '#b')]),
      [('b', 2), ('a', 1)],
    );
  });

  test('usernames are lowercase and unique', () {
    expect(validateHandle('Ann', []), isNotNull);
    expect(validateHandle('ann', [creator('ann')]), 'This username is taken');
    expect(validateHandle('ann_b.2', []), isNull);
  });
}
