import 'package:meetcircle/core/core.dart';

import '../../domain/safety.dart';
import 'safety_cubit.dart';
import 'undo_toast.dart';

/// Asks how long to mute [name], then mutes it.
Future<void> showMuteSheet(BuildContext context, String id, String name) async {
  final length = await context.sheet<MuteLength>(
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mute $name', style: sheet.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'They will not know. You can unmute at any time.',
          style: sheet.text.bodyMedium?.copyWith(
            color: sheet.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final length in MuteLength.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              length.duration == null
                  ? Icons.notifications_off_outlined
                  : Icons.timelapse_rounded,
            ),
            title: Text(length.label),
            onTap: () => sheet.pop(length),
          ),
      ],
    ),
  );
  if (length == null || !context.mounted) return;
  await context.read<SafetyCubit>().mute(id, name, length);
  if (context.mounted) context.toast('$name muted');
}

/// Confirms and blocks [name]. Returns whether the block was made.
Future<bool> confirmBlock(BuildContext context, String id, String name) async {
  final confirmed = await context.confirm(
    title: 'Block $name?',
    message: blockConsequences,
    action: 'Block',
  );
  if (!confirmed || !context.mounted) return false;
  final cubit = context.read<SafetyCubit>();
  final messenger = ScaffoldMessenger.of(context);
  await cubit.block(id, name);
  showUndo(messenger, '$name is blocked', () => cubit.unblock(id));
  return true;
}

const blockConsequences =
    'You will not see events they host or what they write, and they will not see yours. They are not told.';
