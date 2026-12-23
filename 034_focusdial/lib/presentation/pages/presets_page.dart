import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/visuals.dart';
import 'preset_form_page.dart';

class PresetsPage extends StatelessWidget {
  const PresetsPage({super.key});

  void _delete(BuildContext context, TimerPreset preset) {
    final cubit = context.read<CollectionCubit<TimerPreset>>();
    if (cubit.items.length == 1) {
      return context.toast('Keep at least one rhythm');
    }
    cubit.remove(preset.id);
    context.undoToast('${preset.name} deleted', () => cubit.add(preset));
  }

  @override
  Widget build(BuildContext context) {
    final current = context.select((TimerCubit c) => c.state.preset.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Rhythms')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_preset',
        onPressed: () => context.push<void>(const PresetFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New rhythm'),
      ),
      body: CollectionView<TimerPreset>(
        builder: (context, presets) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          itemCount: presets.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, i) {
            final preset = presets[i];
            return AppCard(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
              onTap: () => context.push<void>(PresetFormPage(preset: preset)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preset.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                      ),
                      if (preset.id == current) const Pill('In use'),
                      IconButton(
                        tooltip: 'Delete ${preset.name}',
                        onPressed: () => _delete(context, preset),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CycleBar(preset: preset),
                        const SizedBox(height: 10),
                        Text(
                          preset.openEnded
                              ? preset.summary
                              : '${preset.summary}, long break ${preset.longBreak} min after ${preset.rounds}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One full cycle of a preset, drawn to scale.
class CycleBar extends StatelessWidget {
  const CycleBar({super.key, required this.preset});

  final TimerPreset preset;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 3,
    children: [
      for (var i = 0; i < preset.rounds; i++) ...[
        _segment(preset.focus, context.colors.primary),
        _segment(
          i == preset.rounds - 1 ? preset.longBreak : preset.shortBreak,
          restColor,
        ),
      ],
    ],
  );

  Widget _segment(int minutes, Color color) => Expanded(
    flex: minutes,
    child: Container(
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
