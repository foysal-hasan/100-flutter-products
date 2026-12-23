import 'package:lingoleap/core/core.dart';

import '../../domain/learner.dart';

/// The signed-in learner, stored as a single-record collection.
class LearnerCubit extends CollectionCubit<Learner> {
  LearnerCubit(super.repository);

  static const _newLearnerId = 'me';

  Learner? get learner => items.firstOrNull;

  /// Loads the learner and spends streak freezes on missed days.
  @override
  Future<void> load() async {
    await super.load();
    if (isClosed || state.status != LoadStatus.ready) return;
    final now = DateTime.now();
    final current = learner;
    if (current == null) {
      await add(
        Learner(id: _newLearnerId, hearts: maxHearts, heartsUpdatedAt: now),
      );
      return;
    }
    final covered = current.coverMissedDays(now);
    if (covered != current) await update(covered);
  }

  Future<void> change(Learner Function(Learner learner) change) async {
    final current = learner;
    if (current == null) return;
    final next = change(current);
    if (next != current) await update(next);
  }

  Future<void> loseHeart() => change((l) => l.loseHeart(DateTime.now()));

  Future<void> buy(ShopItem item) => change((l) => l.buy(item, DateTime.now()));

  Future<void> claim(String rewardId, int gems) =>
      change((l) => l.claim(rewardId, gems));

  Future<void> markRead(Iterable<String> noticeIds) =>
      change((l) => l.copyWith(readNotices: {...l.readNotices, ...noticeIds}));
}
