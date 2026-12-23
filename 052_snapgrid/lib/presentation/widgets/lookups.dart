import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/feed.dart';
import '../cubits/snap_settings_cubit.dart';
import '../safety/safety_cubit.dart';

typedef CreatorsCubit = CollectionCubit<Creator>;

extension CreatorContext on BuildContext {
  Creator? creatorOf(String id) => read<CreatorsCubit>().byId(id);

  /// Display name; the signed-in user's comes from the account.
  String nameOf(String id) => id == me
      ? read<AccountCubit>().state.user?.name ?? 'You'
      : creatorOf(id)?.name ?? 'Unknown';

  String handleOf(String id) => creatorOf(id)?.handle ?? 'unknown';

  /// Rebuilds the caller when anything that affects visibility changes.
  FeedRules watchRules() {
    final safety = watch<SafetyCubit>();
    return FeedRules(
      creators: watch<CreatorsCubit>().items,
      isBlocked: safety.isBlocked,
      isMuted: safety.isMuted,
      followedTags: watch<SnapSettingsCubit>().state.followedTags,
    );
  }
}
