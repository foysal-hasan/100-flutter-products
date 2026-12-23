import 'package:radiogarden/core/core.dart';

import '../../domain/station.dart';
import '../cubits/air_actions.dart';
import '../widgets/station_logo.dart';

/// Reorders and removes preset buttons.
class PresetsPage extends StatelessWidget {
  const PresetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Station>>();
    final presets = Presets.of(cubit.items);
    return Scaffold(
      appBar: AppBar(title: const Text('Presets')),
      body: presets.isEmpty
          ? const EmptyState(
              icon: Icons.star_outline_rounded,
              title: 'No presets yet',
              message: 'Star a station to give it a button on the tuner.',
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 24),
              header: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '${presets.length} of ${Presets.limit} used. Drag to change '
                  'the order on the tuner.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              itemCount: presets.length,
              onReorderItem: (from, to) =>
                  Presets.move(cubit.items, from, to).forEach(cubit.update),
              itemBuilder: (context, i) {
                final station = presets[i];
                return ListTile(
                  key: ValueKey(station.id),
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 78,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '${i + 1}',
                            style: context.text.titleMedium,
                          ),
                        ),
                        StationLogo(station: station, size: 44),
                      ],
                    ),
                  ),
                  title: Text(station.name),
                  subtitle: Text('${station.megahertz}, ${station.city}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remove ${station.name}',
                        onPressed: () => context.togglePreset(station),
                        icon: const Icon(Icons.star_rounded),
                        color: context.colors.tertiary,
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.drag_handle_rounded),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
