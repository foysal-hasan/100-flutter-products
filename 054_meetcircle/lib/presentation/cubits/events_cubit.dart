import 'package:meetcircle/core/core.dart';

import '../../domain/attendance.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';

class EventsCubit extends CollectionCubit<Meetup> {
  EventsCubit(super.repository);

  void answer(String id, {int guests = 0, bool isMaybe = false}) => _change(
    id,
    (e) => e.answer(me, now: DateTime.now(), guests: guests, isMaybe: isMaybe),
  );

  void withdraw(String id, [String memberId = me]) =>
      _change(id, (e) => e.withdraw(memberId, DateTime.now()));

  void toggleCheckIn(String id, String memberId) =>
      _change(id, (e) => e.toggleCheckIn(memberId, DateTime.now()));

  void toggleClaim(String id, String itemId) =>
      _change(id, (e) => e.toggleClaim(itemId, me));

  void post(String id, String text, {bool isAnnouncement = false}) {
    if (text.trim().isEmpty) return;
    _change(
      id,
      (e) => e.copyWith(
        posts: [
          ...e.posts,
          EventPost(
            id: newId(),
            authorId: me,
            text: text.trim(),
            at: DateTime.now(),
            isAnnouncement: isAnnouncement && e.isHosting,
          ),
        ],
      ),
    );
  }

  void deletePost(String id, String postId) => _change(
    id,
    (e) => e.copyWith(posts: e.posts.where((p) => p.id != postId).toList()),
  );

  void review(String id, int stars, String text) => _change(
    id,
    (e) => e.review(
      Review(by: me, stars: stars, text: text.trim(), at: DateTime.now()),
    ),
  );

  void cancel(String id, String reason) => _change(
    id,
    (e) => e.copyWith(cancelReason: reason.trim(), changedAt: DateTime.now()),
  );

  /// Saves edited details. A new time or place is flagged for attendees, and
  /// extra seats go to the waitlist.
  Future<bool> saveDetails(Meetup next) {
    final before = byId(next.id);
    if (before == null) return add(next);
    final now = DateTime.now();
    final moved =
        before.startsAt != next.startsAt ||
        before.endsAt != next.endsAt ||
        before.place != next.place;
    return update((moved ? next.copyWith(changedAt: now) : next).promote(now));
  }

  void _change(String id, Meetup Function(Meetup event) change) {
    final event = byId(id);
    if (event == null) return;
    final next = change(event);
    if (next != event) update(next);
  }
}
