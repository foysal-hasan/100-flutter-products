import 'package:solemate/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/shoe_size.dart';
import '../cubits/preferences_cubit.dart';

/// Core settings with the shop's own preferences.
class StoreSettingsPage extends StatelessWidget {
  const StoreSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Solemate',
    sections: [_SizeSection(), _InboxSection()],
    privacy: [
      'Your foot measurements are used only to suggest sizes.',
      'Draw tickets are random. Spending more never improves your odds.',
      'Orders, addresses and alerts stay in your account until you delete it.',
      'We do not sell or share your data.',
    ],
  );
}

class _SizeSection extends StatelessWidget {
  const _SizeSection();

  @override
  Widget build(BuildContext context) => SettingsSection(
    title: 'Show sizes as',
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<SizeSystem>(
            showSelectedIcon: false,
            segments: [
              for (final system in SizeSystem.values)
                ButtonSegment(value: system, label: Text(system.label)),
            ],
            selected: {context.sizes},
            onSelectionChanged: (systems) =>
                context.read<PreferencesCubit>().setSizes(systems.first),
          ),
        ),
      ),
    ],
  );
}

class _InboxSection extends StatelessWidget {
  const _InboxSection();

  static const _hints = {
    NoticeKind.drop: 'Openings and draw results',
    NoticeKind.size: 'Restocks of sizes you watch',
    NoticeKind.price: 'Markdowns on saved pairs',
    NoticeKind.order: 'Every step of a delivery',
  };

  @override
  Widget build(BuildContext context) {
    final muted = context.watch<PreferencesCubit>().state.muted;
    return SettingsSection(
      title: 'Inbox',
      children: [
        for (final kind in NoticeKind.values)
          SwitchListTile(
            title: Text(kind.label),
            subtitle: Text(_hints[kind]!),
            value: !muted.contains(kind),
            onChanged: (isOn) =>
                context.read<PreferencesCubit>().setMuted(kind, muted: !isOn),
          ),
      ],
    );
  }
}
