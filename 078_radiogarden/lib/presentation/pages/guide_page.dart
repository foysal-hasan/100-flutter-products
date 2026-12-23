import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../widgets/now_playing_bar.dart';
import '../widgets/program_tile.dart';

enum _Scope { all, followed, presets }

/// Programme guide: what is on now and what starts later, by day.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  _Scope _scope = _Scope.all;
  int _dayOffset = 0;

  bool _includes(Airwaves air, Program program) => switch (_scope) {
    _Scope.all => true,
    _Scope.followed => air.isFollowed(program.id),
    _Scope.presets => air.station(program.stationId)?.isPreset ?? false,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Guide')),
    bottomNavigationBar: const NowPlayingBar(),
    body: CollectionView<Program>(
      builder: (context, programs) {
        final air = context.watchAir();
        final now = DateTime.now();
        final day = DateTime(now.year, now.month, now.day + _dayOffset);
        final live = _dayOffset > 0
            ? <({Program program, DateTime at})>[]
            : [
                for (final p in programs)
                  if (p.airingSince(now) case final since?)
                    if (_includes(air, p)) (program: p, at: since),
              ];
        final later = air
            .schedule(day)
            .where((s) => s.at.isAfter(now) && _includes(air, s.program))
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SegmentedButton<_Scope>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: _Scope.all, label: Text('All')),
                ButtonSegment(value: _Scope.followed, label: Text('Followed')),
                ButtonSegment(value: _Scope.presets, label: Text('Presets')),
              ],
              selected: {_scope},
              onSelectionChanged: (s) => setState(() => _scope = s.first),
            ),
            const SizedBox(height: 12),
            ChoiceChips<int>(
              values: const [0, 1, 2, 3, 4, 5, 6],
              selected: _dayOffset,
              labelOf: (d) => switch (d) {
                0 => 'Today',
                1 => 'Tomorrow',
                _ => Fmt.weekday(DateTime(now.year, now.month, now.day + d)),
              },
              onSelected: (d) => setState(() => _dayOffset = d),
            ),
            if (live.isEmpty && later.isEmpty)
              EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'Nothing scheduled',
                message: _scope == _Scope.followed
                    ? 'Follow a programme to see it here.'
                    : 'Try another day.',
                actionLabel: _scope == _Scope.all ? null : 'Show everything',
                onAction: () => setState(() => _scope = _Scope.all),
              ),
            if (live.isNotEmpty) SectionHeader('On air now, ${live.length}'),
            for (final slot in live)
              ProgramTile(
                air: air,
                program: slot.program,
                at: slot.at,
                showStation: true,
              ),
            if (later.isNotEmpty)
              SectionHeader(_dayOffset == 0 ? 'Later today' : Fmt.weekday(day)),
            for (final slot in later)
              ProgramTile(
                air: air,
                program: slot.program,
                at: slot.at,
                showStation: true,
              ),
          ],
        );
      },
    ),
  );
}
