import 'package:museo/core/core.dart';

import '../../domain/tour.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/tour_cubit.dart';
import '../guide_context.dart';
import '../widgets/bits.dart';
import '../widgets/work_tiles.dart';
import 'live_tour_page.dart';
import 'tour_form_page.dart';

class TourPage extends StatelessWidget {
  const TourPage({super.key, required this.tourId});

  final String tourId;

  Future<void> _start(BuildContext context, Tour tour) async {
    final cubit = context.read<TourCubit>();
    if (cubit.state.isActive && cubit.state.tour!.id != tour.id) {
      final replace = await context.confirm(
        title: 'Start this tour instead?',
        message: 'You are still on ${cubit.state.tour!.title}.',
        action: 'Start',
      );
      if (!replace || !context.mounted) return;
    }
    if (cubit.state.tour?.id != tour.id) {
      cubit.start(tour, context.worksOf(tour.stops));
    }
    await context.push<void>(const LiveTourPage());
  }

  void _delete(BuildContext context, Tour tour) {
    final cubit = context.read<CollectionCubit<Tour>>()..remove(tour.id);
    showUndo(context, '${tour.title} deleted', () => cubit.add(tour));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final tour = context.watch<CollectionCubit<Tour>>().byId(tourId);
    if (tour == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.route_rounded,
          title: 'This tour was deleted',
        ),
      );
    }
    final works = context.worksOf(tour.stops);
    final building = context.watchBuilding();
    final stepFree = context.watch<SettingsCubit>().state.stepFree;
    final minutes = tourMinutes(works, building, stepFree: stepFree);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (tour.mine) ...[
            IconButton(
              tooltip: 'Edit tour',
              onPressed: () => context.push<void>(TourFormPage(existing: tour)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete tour',
              onPressed: () => _delete(context, tour),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            onPressed: works.isEmpty ? null : () => _start(context, tour),
            icon: const Icon(Icons.headphones_rounded, size: 20),
            label: Text(
              context.watch<TourCubit>().state.tour?.id == tour.id
                  ? 'Continue tour'
                  : 'Start tour',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(tour.title, style: context.text.headlineLarge),
          const SizedBox(height: Gap.sm),
          Text(
            tour.about,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: 10,
            children: [
              for (final (label, value) in [
                ('Stops', '${works.length}'),
                ('Minutes', '$minutes'),
                ('Rooms', '${works.map((w) => w.roomId).toSet().length}'),
              ])
                Expanded(
                  child: StatTile(label: label, value: value),
                ),
            ],
          ),
          const SectionHeader('Stops'),
          for (final (i, w) in works.indexed) ...[
            if (i == 0 || works[i - 1].roomId != w.roomId)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.roomName(w.roomId),
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            WorkRow(w),
          ],
        ],
      ),
    );
  }
}
