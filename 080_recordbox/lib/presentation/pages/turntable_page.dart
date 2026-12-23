import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../cubits/turntable_cubit.dart';
import '../widgets/record_tile.dart';
import '../widgets/track_list.dart';
import '../widgets/turntable.dart';
import 'spins_page.dart';
import 'stylus_page.dart';

class TurntablePage extends StatelessWidget {
  const TurntablePage({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<TurntableCubit>();
    final state = deck.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Turntable'),
        actions: [
          IconButton(
            tooltip: 'Listening history',
            onPressed: () => context.push<void>(const SpinsPage()),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Stylus',
            onPressed: () => context.push<void>(const StylusPage()),
            icon: const Icon(Icons.straighten_rounded),
          ),
        ],
      ),
      body: CollectionView<VinylRecord>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Turntable(
              color: state.record == null ? null : Color(state.record!.color),
              progress: state.progress,
              isPlaying: state.isPlaying,
              rpm: state.record?.format.rpm ?? 33,
            ),
            const SizedBox(height: 18),
            if (state.record case final record?)
              _NowPlaying(record: record)
            else
              const _Suggestions(),
          ],
        ),
      ),
    );
  }
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying({required this.record});

  final VinylRecord record;

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<TurntableCubit>();
    final state = deck.state;
    final position = state.position;
    final next = record.sides.length < 2
        ? null
        : record.sides[(record.sides.indexOf(state.side) + 1) %
              record.sides.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          state.isSideOver
              ? 'Side ${state.side} is over'
              : position?.track.title ?? record.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.headlineSmall,
        ),
        Text(
          '${record.artist}, ${record.title}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        LinearProgressIndicator(
          value: state.progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          backgroundColor: context.colors.outlineVariant,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(Fmt.clock(Duration(seconds: state.elapsed))),
            Text('Side ${state.side}'),
            Text(Fmt.clock(Duration(seconds: state.length))),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: state.isSideOver && next != null
                  ? FilledButton.icon(
                      onPressed: () => deck
                        ..flip()
                        ..toggle(),
                      icon: const Icon(Icons.flip_rounded),
                      label: Text('Flip to $next'),
                    )
                  : FilledButton.icon(
                      onPressed: state.isSideOver ? null : deck.toggle,
                      icon: Icon(
                        state.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        state.isPlaying ? 'Lift needle' : 'Drop needle',
                      ),
                    ),
            ),
            if (next != null && !state.isSideOver)
              IconButton.outlined(
                tooltip: 'Flip to side $next',
                onPressed: deck.flip,
                icon: const Icon(Icons.flip_rounded),
              ),
            IconButton.outlined(
              tooltip: 'Take record off',
              onPressed: () {
                final isLogged = deck.takeOff();
                context.toast(
                  isLogged
                      ? 'Spin saved to your history'
                      : 'Under a minute, so not logged',
                );
              },
              icon: const Icon(Icons.eject_rounded),
            ),
          ],
        ),
        const SizedBox(height: 18),
        TrackList(
          record: record,
          side: state.side,
          current: position?.track,
          onTap: deck.cue,
        ),
      ],
    );
  }
}

/// What to play next: neglected records, with a genre filter.
class _Suggestions extends StatefulWidget {
  const _Suggestions();

  @override
  State<_Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends State<_Suggestions> {
  String? _genre;

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final playable = crate.neglected.where((r) => r.tracks.isNotEmpty).toList();
    final genres = {for (final r in playable) r.genre}.toList()..sort();
    final shown = playable
        .where((r) => _genre == null || r.genre == _genre)
        .take(5)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What are you in the mood for?', style: context.text.titleLarge),
        const SizedBox(height: 12),
        ChoiceChips<String?>(
          values: [null, ...genres],
          selected: genres.contains(_genre) ? _genre : null,
          labelOf: (g) => g ?? 'Surprise me',
          onSelected: (g) => setState(() => _genre = g),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          const EmptyState(
            icon: Icons.album_outlined,
            title: 'Nothing to play',
            message: 'Add a record with its tracks to use the turntable.',
          ),
        for (final record in shown)
          RecordTile(
            record: record,
            subtitle: switch (crate.spinsOf(record.id).firstOrNull) {
              final spin? => 'Last played ${Fmt.ago(spin.at)}',
              null => 'Never played',
            },
            trailing: IconButton.filled(
              tooltip: 'Play ${record.title}',
              onPressed: () => context.read<TurntableCubit>()
                ..load(record)
                ..toggle(),
              icon: const Icon(Icons.play_arrow_rounded),
            ),
          ),
      ],
    );
  }
}
