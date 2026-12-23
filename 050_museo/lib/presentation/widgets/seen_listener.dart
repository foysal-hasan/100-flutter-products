import 'package:museo/core/core.dart';

import '../../domain/tour.dart';
import '../cubits/audio_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../guide_context.dart';

/// Stamps the passport when a narration is heard to the end.
class SeenListener extends StatelessWidget {
  const SeenListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<AudioCubit, AudioState>(
    listenWhen: (before, after) =>
        before.artwork == after.artwork && !before.ended && after.ended,
    listener: (context, audio) {
      final work = audio.artwork!;
      final enabled = context.read<SettingsCubit>().state.autoSeen;
      final seen = context.read<CollectionCubit<SeenWork>>().byId(work.id);
      if (enabled && seen == null) context.toggleSeen(work);
    },
    child: child,
  );
}
