import 'dart:async';

import 'package:amora/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/profile.dart';

enum LikeResult { sent, matched, outOfLikes }

/// Decisions about other people and the chats that follow.
class PeopleCubit extends CollectionCubit<Profile> {
  PeopleCubit(super.repository);

  static const _replies = [
    'Ha, I like that. Tell me more!',
    'That made me smile.',
    'Okay, that is a very good answer.',
    'Same, honestly. What about weekends?',
  ];

  final Set<Timer> _timers = {};

  /// Last person passed in this session, for undo.
  String? _lastPassed;

  bool get canUndo =>
      _lastPassed != null && byId(_lastPassed!)?.decision == Decision.passed;

  LikeResult like(String id, {String note = ''}) {
    final profile = byId(id);
    final now = DateTime.now();
    if (profile == null || likesLeft(items, now) == 0) {
      return LikeResult.outOfLikes;
    }
    final next = profile.copyWith(
      decision: Decision.liked,
      decidedAt: () => now,
      yourNote: note.trim(),
      messages: [
        // Notes sent with a like open the conversation.
        if (profile.likesYou && profile.likedYouNote.isNotEmpty)
          ChatLine(
            id: newId(),
            text: profile.likedYouNote,
            isMine: false,
            at: profile.likedYouAt!,
          ),
        if (note.trim().isNotEmpty)
          ChatLine(id: newId(), text: note.trim(), isMine: true, at: now),
      ],
    );
    update(next);
    return next.isMatch ? LikeResult.matched : LikeResult.sent;
  }

  void pass(String id) {
    _lastPassed = id;
    _change(
      id,
      (p) => p.copyWith(decision: Decision.passed, decidedAt: DateTime.now),
    );
  }

  void undoPass() {
    final id = _lastPassed;
    if (id == null || !canUndo) return;
    _lastPassed = null;
    _reconsider(id);
  }

  void revisitPassed() {
    for (final p in items.where((p) => p.decision == Decision.passed)) {
      _reconsider(p.id);
    }
  }

  void _reconsider(String id) => _change(
    id,
    (p) => p.copyWith(decision: Decision.none, decidedAt: () => null),
  );

  void send(String id, String text) {
    if (text.trim().isEmpty || !(byId(id)?.isMatch ?? false)) return;
    _append(id, text.trim(), isMine: true);
    _after(1500, () {
      final count = byId(id)?.messages.length ?? 0;
      _append(id, _replies[count % _replies.length], isMine: false);
    });
  }

  /// Adds a date proposal to the chat.
  void sendDate(String id, String idea, String dateId) =>
      _append(id, idea, isMine: true, dateId: dateId);

  void receive(String id, String text) => _append(id, text, isMine: false);

  void markRead(String id) {
    if ((byId(id)?.unread ?? 0) == 0) return;
    _change(
      id,
      (p) => p.copyWith(messages: [for (final m in p.messages) m.asRead()]),
    );
  }

  /// Ends a match for both sides.
  void unmatch(String id) => _change(id, (p) => p.copyWith(isEnded: true));

  void rematch(String id) => _change(id, (p) => p.copyWith(isEnded: false));

  void _append(
    String id,
    String text, {
    required bool isMine,
    String? dateId,
  }) => _change(
    id,
    (p) => !p.isMatch
        ? p
        : p.copyWith(
            messages: [
              ...p.messages,
              ChatLine(
                id: newId(),
                text: text,
                isMine: isMine,
                at: DateTime.now(),
                isRead: isMine,
                dateId: dateId,
              ),
            ],
          ),
  );

  void _change(String id, Profile Function(Profile profile) change) {
    final profile = byId(id);
    if (profile != null) update(change(profile));
  }

  void _after(int milliseconds, void Function() action) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: milliseconds), () {
      _timers.remove(timer);
      if (!isClosed) action();
    });
    _timers.add(timer);
  }

  @override
  Future<void> close() {
    for (final timer in _timers) {
      timer.cancel();
    }
    return super.close();
  }
}
