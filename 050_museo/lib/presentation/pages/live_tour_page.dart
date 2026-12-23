import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../cubits/audio_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/tour_cubit.dart';
import '../guide_context.dart';
import '../widgets/audio_player.dart';
import '../widgets/painting.dart';
import '../widgets/route_view.dart';
import 'artwork_page.dart';

/// One stop at a time: directions, the work, its narration.
class LiveTourPage extends StatelessWidget {
  const LiveTourPage({super.key});

  void _next(BuildContext context, Artwork work) {
    final seen = context.read<CollectionCubit<SeenWork>>();
    if (seen.byId(work.id) == null) context.toggleSeen(work);
    context.read<AudioCubit>().stop();
    context.read<TourCubit>().next();
  }

  Future<void> _quit(BuildContext context) async {
    final cubit = context.read<TourCubit>();
    final navigator = Navigator.of(context);
    final confirmed = await context.confirm(
      title: 'End this tour?',
      message: 'Works you have seen stay in your passport.',
      action: 'End tour',
    );
    if (!confirmed) return;
    navigator.pop();
    cubit.stop();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TourCubit, TourState>(
    builder: (context, state) {
      final work = state.current;
      if (work == null) return _Finished(state: state);
      final building = context.watchBuilding();
      final route = state.fromRoom == work.roomId
          ? null
          : building.route(
              state.fromRoom,
              work.roomId,
              stepFree: context.watch<SettingsCubit>().state.stepFree,
            );
      final last = state.index == state.works.length - 1;
      return Scaffold(
        appBar: AppBar(
          title: Text('Stop ${state.index + 1} of ${state.works.length}'),
          actions: [
            TextButton(
              onPressed: () => _quit(context),
              child: const Text('End'),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (state.index + 1) / state.works.length,
              minHeight: 4,
              color: context.colors.tertiary,
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              spacing: 10,
              children: [
                if (state.index > 0)
                  OutlinedButton(
                    onPressed: context.read<TourCubit>().back,
                    child: const Text('Back'),
                  ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _next(context, work),
                    child: Text(last ? 'Finish tour' : 'Next stop'),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: _Stop(work: work, route: route, building: building),
      );
    },
  );
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.work,
    required this.route,
    required this.building,
  });

  final Artwork work;
  final WalkRoute? route;
  final Building building;

  @override
  Widget build(BuildContext context) => ListView(
    key: ValueKey(work.id),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    children: [
      GestureDetector(
        onTap: () => context.push<void>(ArtworkPage(artworkId: work.id)),
        child: SizedBox(height: 230, child: Painting(work)),
      ),
      const SizedBox(height: Gap.lg),
      Text(work.title, style: context.text.headlineMedium),
      Text(
        '${work.artist}, ${work.year}. No. ${work.stop} in '
        '${context.roomName(work.roomId)}.',
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.md),
      AudioPlayer(artwork: work),
      const SizedBox(height: Gap.lg),
      if (route != null) ...[
        const SectionHeader(
          'How to get there',
          padding: EdgeInsets.only(bottom: 8),
        ),
        RouteView(route: route!, building: building),
      ] else
        Text(
          'Stay in this room and look for number ${work.stop}.',
          style: context.text.titleMedium,
        ),
    ],
  );
}

class _Finished extends StatelessWidget {
  const _Finished({required this.state});

  final TourState state;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: EmptyState(
      icon: Icons.verified_rounded,
      title: state.isActive ? 'Tour complete' : 'No tour in progress',
      message: state.isActive
          ? '${state.works.length} works added to your passport. The cafe is '
                'on the ground floor.'
          : 'Pick one from the Tours tab.',
      actionLabel: 'Done',
      onAction: () {
        final cubit = context.read<TourCubit>();
        Navigator.of(context).popUntil((route) => route.isFirst);
        cubit.stop();
      },
    ),
  );
}
