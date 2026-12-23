import 'package:courseway/core/core.dart';

import '../../domain/profile.dart';

/// The learner's lists, stored as a single-record collection.
class ProfileCubit extends CollectionCubit<LearnerProfile> {
  ProfileCubit(super.repository);

  static const _empty = LearnerProfile(id: 'me');

  LearnerProfile get profile => items.firstOrNull ?? _empty;

  Future<void> change(
    LearnerProfile Function(LearnerProfile profile) change,
  ) async {
    final next = change(profile);
    await (items.isEmpty ? add(next) : update(next));
  }
}
