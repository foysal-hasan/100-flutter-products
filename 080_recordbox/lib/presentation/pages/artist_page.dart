import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';
import '../widgets/want_tile.dart';

/// Everything by one artist: owned, wanted and time spent listening.
class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final owned = crate.records.where((r) => r.artist == name).toList()
      ..sort((a, b) => a.year.compareTo(b.year));
    final wanted = crate.wants.where((w) => w.artist == name).toList();
    final seconds = [
      for (final r in owned) ...crate.spinsOf(r.id),
    ].fold<int>(0, (sum, Spin s) => sum + s.seconds);
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: owned.length == 1 ? 'record' : 'records',
                  value: '${owned.length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'listened',
                  value: '${(seconds / 3600).toStringAsFixed(1)} h',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'value',
                  value: context.money(
                    owned.fold(0, (sum, r) => sum + r.valueCents),
                    short: true,
                  ),
                ),
              ),
            ],
          ),
          const SectionHeader('In your crate'),
          for (final record in owned) RecordTile(record: record),
          if (owned.isEmpty) const Text('Nothing yet.'),
          if (wanted.isNotEmpty) const SectionHeader('On your wantlist'),
          for (final want in wanted) WantTile(crate: crate, want: want),
        ],
      ),
    );
  }
}
