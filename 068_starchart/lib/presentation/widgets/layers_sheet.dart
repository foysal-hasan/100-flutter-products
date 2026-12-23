import 'package:starchart/core/core.dart';

import '../cubits/settings_cubit.dart';

/// Switches for the parts of the sky map.
class LayersSheet extends StatelessWidget {
  const LayersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SkySettingsCubit>();
    final settings = cubit.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Map layers', style: context.text.titleLarge),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Constellation lines'),
          value: settings.showLines,
          onChanged: (v) => cubit.save(settings.copyWith(showLines: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Constellation names'),
          value: settings.showNames,
          onChanged: (v) => cubit.save(settings.copyWith(showNames: v)),
        ),
        const SizedBox(height: 8),
        Text(
          'Hold the map over your head with N facing north. East is on the left because you are looking up.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
