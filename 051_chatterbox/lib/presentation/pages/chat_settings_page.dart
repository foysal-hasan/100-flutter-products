import 'package:chatterbox/core/core.dart';

import '../cubits/chat_settings_cubit.dart';
import '../safety/safety_page.dart';
import '../widgets/reaction_icon.dart';

/// Core settings plus the messaging preferences.
class ChatSettingsPage extends StatelessWidget {
  const ChatSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ChatSettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'Chatterbox',
      privacy: const [
        'Messages, contacts and preferences are stored on this device by the '
            'built-in demo backend.',
        'Nobody you block or report is told about it.',
        'Read receipts are shared both ways: turn them off and you stop '
            'seeing them too.',
        'Message requests stay unread for the sender until you accept.',
      ],
      sections: [
        SettingsSection(
          title: 'Chats',
          children: [
            _Labeled(
              label: 'Message text size',
              child: SegmentedButton<BubbleText>(
                showSelectedIcon: false,
                segments: [
                  for (final size in BubbleText.values)
                    ButtonSegment(value: size, label: Text(size.label)),
                ],
                selected: {settings.bubbleText},
                onSelectionChanged: (s) => cubit.setBubbleText(s.first),
              ),
            ),
            _Labeled(
              label: 'Double-tap reaction',
              child: ReactionPicker(
                size: 24,
                selected: settings.quickReaction,
                onSelected: cubit.setQuickReaction,
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Privacy',
          children: [
            SwitchListTile(
              title: const Text('Read receipts'),
              subtitle: const Text('Off hides them for you and for others'),
              value: settings.sendsReadReceipts,
              onChanged: (on) => cubit.setReadReceipts(on: on),
            ),
            SwitchListTile(
              title: const Text('Message requests'),
              subtitle: const Text('Let people outside your contacts write'),
              value: settings.allowsRequests,
              onChanged: (on) => cubit.setAllowsRequests(on: on),
            ),
            ListTile(
              title: const Text('Disappearing by default'),
              subtitle: const Text('For chats you start from now on'),
              trailing: DropdownButton<Duration?>(
                value: settings.disappearAfter,
                underline: const SizedBox.shrink(),
                items: [
                  for (final (label, value) in lifetimes)
                    DropdownMenuItem(value: value, child: Text(label)),
                ],
                onChanged: cubit.setDisappearAfter,
              ),
            ),
            ListTile(
              title: const Text('Blocked, muted and reports'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const SafetyPage()),
            ),
          ],
        ),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(label, style: context.text.bodyLarge),
        child,
      ],
    ),
  );
}
