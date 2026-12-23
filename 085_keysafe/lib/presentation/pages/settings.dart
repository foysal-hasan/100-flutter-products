import 'package:keysafe/core/core.dart';

import '../../domain/csv.dart';
import '../../domain/item.dart';
import '../cubits/lock_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/vault_controller.dart';
import '../widgets/pin_setup.dart';
import '../widgets/vault_widgets.dart';
import 'activity_page.dart';
import 'import_page.dart';
import 'trash_page.dart';

class VaultSettingsPage extends StatelessWidget {
  const VaultSettingsPage({super.key});

  Future<void> _setPin(BuildContext context) async {
    final pin = await context.sheet<String>((_) => const PinSetup());
    if (pin == null || !context.mounted) return;
    context.read<LockCubit>().setPin(pin);
    context.toast('PIN lock is on');
  }

  Future<void> _removePin(BuildContext context) async {
    final confirmed = await context.confirm(
      title: 'Turn off the PIN lock?',
      action: 'Turn off',
    );
    if (confirmed && context.mounted) context.read<LockCubit>().removePin();
  }

  Future<void> _export(BuildContext context) async {
    final confirmed = await context.confirm(
      title: 'Copy logins as readable text?',
      message:
          'Anyone who gets the text can read every password in it. The '
          'clipboard is cleared after your chosen time.',
      action: 'Copy',
    );
    if (!confirmed || !context.mounted) return;
    final items = context.read<CollectionCubit<VaultItem>>().items;
    await VaultController.of(context).copyText(writeLogins(items));
    if (context.mounted) context.toast('Logins copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<LockCubit>();
    final hasPin = lock.state.hasPin;
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final trashed = context
        .watch<CollectionCubit<VaultItem>>()
        .items
        .where((i) => i.isInTrash)
        .length;
    return SettingsPage(
      appName: 'KeySafe',
      sections: [
        const Padding(padding: EdgeInsets.only(top: 14), child: DemoNotice()),
        SettingsSection(
          title: 'Security',
          children: [
            SwitchListTile(
              title: const Text('PIN lock'),
              subtitle: const Text('Hides the screen, does not encrypt'),
              value: hasPin,
              onChanged: (on) => on ? _setPin(context) : _removePin(context),
            ),
            if (hasPin) ...[
              ListTile(
                title: const Text('Change PIN'),
                onTap: () => _setPin(context),
              ),
              ListTile(title: const Text('Lock now'), onTap: lock.lock),
              _Choice(
                title: 'Lock after leaving',
                options: const {0: 'Now', 60: '1 min', 300: '5 min'},
                selected: settings.lockDelay,
                onSelected: (v) => cubit.save(settings.copyWith(lockDelay: v)),
              ),
            ],
            _Choice(
              title: 'Clear clipboard',
              options: const {15: '15 s', 30: '30 s', 0: 'Never'},
              selected: settings.clipboardSeconds,
              onSelected: (v) =>
                  cubit.save(settings.copyWith(clipboardSeconds: v)),
            ),
            _Choice(
              title: 'Old after',
              options: const {90: '90 d', 180: '180 d', 365: '1 y'},
              selected: settings.maxAgeDays,
              onSelected: (v) => cubit.save(settings.copyWith(maxAgeDays: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Vault',
          children: [
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const Text('Activity'),
              onTap: () => context.push<void>(const ActivityPage()),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Trash'),
              trailing: trashed == 0 ? null : Text('$trashed'),
              onTap: () => context.push<void>(const TrashPage()),
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: const Text('Import logins'),
              onTap: () => context.push<void>(const ImportPage()),
            ),
            ListTile(
              leading: const Icon(Icons.upload_rounded),
              title: const Text('Copy logins as CSV'),
              onTap: () => _export(context),
            ),
          ],
        ),
      ],
      privacy: const [
        'This is a demo. The vault and the PIN are stored unencrypted on this '
            'device. Do not enter real passwords.',
        'The PIN hides the screen only. It does not protect the stored data.',
        'Passwords, passphrases and PINs come from the secure random source '
            'of your device.',
        'The activity log stores item names, never secrets.',
        'Export my data copies the whole demo vault as readable text.',
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<int, String> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: SegmentedButton<int>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 9)),
      ),
      segments: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ButtonSegment(value: value, label: Text(label)),
      ],
      selected: {selected},
      onSelectionChanged: (v) => onSelected(v.first),
    ),
  );
}
