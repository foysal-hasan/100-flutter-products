import 'package:railmate/core/core.dart';

import '../rail_context.dart';

/// Station search. Pops with the station id.
class StationPickerPage extends StatefulWidget {
  const StationPickerPage({super.key, required this.title});

  final String title;

  @override
  State<StationPickerPage> createState() => _StationPickerPageState();
}

class _StationPickerPageState extends State<StationPickerPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = context.watch<LineCubit>().items;
    final needle = _search.text.trim().toLowerCase();
    final found =
        context
            .watch<StationCubit>()
            .items
            .where((s) => s.name.toLowerCase().contains(needle))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SearchField(
            controller: _search,
            hint: 'Station name',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          if (found.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No station found',
              actionLabel: 'Clear search',
              onAction: () => setState(_search.clear),
            ),
          for (final station in found)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(station.name, style: context.text.titleSmall),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  for (final line in lines)
                    if (line.stationIds.contains(station.id))
                      Container(
                        width: 18,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Color(line.color),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                ],
              ),
              onTap: () => context.pop(station.id),
            ),
        ],
      ),
    );
  }
}
