import 'package:museo/core/core.dart';

import '../../domain/tour.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/tour_cubit.dart';
import '../guide_context.dart';
import '../widgets/audio_player.dart';
import '../widgets/painting.dart';
import 'live_tour_page.dart';
import 'tour_form_page.dart';
import 'tour_page.dart';

class ToursPage extends StatelessWidget {
  const ToursPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tours')),
    bottomNavigationBar: const MiniPlayer(),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_tour',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const TourFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Make a tour'),
    ),
    body: CollectionView<Tour>(
      builder: (context, tours) {
        final live = context.watch<TourCubit>().state;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
          children: [
            if (live.isActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AppCard(
                  color: context.colors.primary,
                  onTap: () => context.push<void>(const LiveTourPage()),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Continue ${live.tour!.title}, stop '
                          '${(live.index + 1).clamp(1, live.works.length)} of '
                          '${live.works.length}',
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: context.colors.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            for (final (title, items) in [
              ('By the museum', tours.where((t) => !t.mine)),
              ('Made by you', tours.where((t) => t.mine)),
            ])
              if (items.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                ),
                for (final t in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _TourCard(tour: t),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _TourCard extends StatelessWidget {
  const _TourCard({required this.tour});

  final Tour tour;

  @override
  Widget build(BuildContext context) {
    final works = context.worksOf(tour.stops);
    final minutes = tourMinutes(
      works,
      context.watchBuilding(),
      stepFree: context.watch<SettingsCubit>().state.stepFree,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(TourPage(tourId: tour.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 96,
            child: Row(
              spacing: 2,
              children: [
                for (final w in works.take(4)) Expanded(child: Painting(w)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tour.title, style: context.text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  tour.about,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${works.length} stops, about $minutes min',
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
