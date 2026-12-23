import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';

/// Core settings with the store's own preferences.
class StoreSettingsPage extends StatelessWidget {
  const StoreSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Gadgetry',
    sections: [_ShoppingSection(), _InboxSection()],
    privacy: [
      'Match scores are calculated on this device from public specifications.',
      'Serial numbers are used for warranty and repairs only.',
      'Erase a device before a repair, return or trade-in. We never look at '
          'its contents.',
      'We do not sell or share your data.',
    ],
  );
}

class _ShoppingSection extends StatelessWidget {
  const _ShoppingSection();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final priorities = preferences.state.priorities;
    return SettingsSection(
      title: 'Shopping',
      children: [
        for (final trait in Trait.values)
          SwitchListTile(
            title: Text('${trait.label} matters to me'),
            value: priorities.contains(trait),
            onChanged: (isOn) => preferences.setPriorities(
              isOn
                  ? {...priorities, trait}
                  : priorities.where((t) => t != trait).toSet(),
            ),
          ),
        SwitchListTile(
          title: const Text('Suggest monthly payments'),
          subtitle: const Text('Preselects 12 months at checkout'),
          value: preferences.state.prefersInstalments,
          onChanged: (value) => preferences.setInstalments(isPreferred: value),
        ),
      ],
    );
  }
}

class _InboxSection extends StatelessWidget {
  const _InboxSection();

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    return SettingsSection(
      title: 'Inbox',
      children: [
        for (final kind in NoticeKind.values)
          SwitchListTile(
            title: Text(kind.label),
            value: !preferences.state.muted.contains(kind),
            onChanged: (isOn) => preferences.setMuted(kind, isMuted: !isOn),
          ),
      ],
    );
  }
}
