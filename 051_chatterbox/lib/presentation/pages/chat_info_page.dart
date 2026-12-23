import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../../domain/inbox.dart';
import '../cubits/chat_settings_cubit.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/group_members.dart';
import '../widgets/names.dart';
import 'contact_page.dart';
import 'group_form_page.dart';
import 'shared_media_page.dart';

/// Details and controls of one chat.
class ChatInfoPage extends StatelessWidget {
  const ChatInfoPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    context.watch<CollectionCubit<Contact>>();
    context.watch<SafetyCubit>();
    final chat = context.select((MessengerCubit c) => c.byId(id));
    if (chat == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.forum_outlined,
          title: 'This chat is no longer here',
        ),
      );
    }
    final contact = chat.isGroup
        ? null
        : context.contactOf(chat.memberIds.first);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (chat.isGroup && chat.isAdmin && !chat.hasLeft)
            IconButton(
              tooltip: 'Edit group',
              onPressed: () => context.push<void>(GroupFormPage(chat: chat)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Center(child: ChatAvatar(chat, size: 96)),
          const SizedBox(height: 14),
          Text(
            context.titleOf(chat),
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            contact == null
                ? chat.description.isEmpty
                      ? 'No description'
                      : chat.description
                : '@${contact.handle}  ·  ${presenceOf(contact)}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          _Controls(chat),
          if (chat.isGroup)
            GroupMembers(chat: chat)
          else
            SettingsSection(
              title: 'Contact',
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text('View contact'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(ContactPage(id: chat.memberIds.first)),
                ),
              ],
            ),
          _DangerZone(chat),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls(this.chat);

  final Conversation chat;

  Future<void> _pickLifetime(BuildContext context) async {
    final choice = await context.sheet<(String, Duration?)>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Disappearing messages', style: sheet.text.titleLarge),
          Text(
            'Applies to messages sent from now on, for everyone in the chat.',
            style: sheet.text.bodyMedium,
          ),
          const SizedBox(height: 8),
          for (final option in lifetimes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option.$1),
              trailing: option.$2 == chat.disappearAfter
                  ? Icon(Icons.check_rounded, color: sheet.colors.primary)
                  : null,
              onTap: () => sheet.pop(option),
            ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice.$2 == chat.disappearAfter) return;
    context.read<MessengerCubit>().setDisappearAfter(
      chat.id,
      choice.$2,
      context.myFirstName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.read<SafetyCubit>();
    final muted = safety.isMuted(chat.id);
    final shared = searchMessages([
      chat,
    ], now: DateTime.now()).where((h) => h.message.attachment != null).length;
    return SettingsSection(
      title: 'This chat',
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_off_outlined),
          title: const Text('Mute'),
          value: muted,
          onChanged: (_) => muted
              ? safety.unmute(chat.id)
              : showMuteSheet(context, chat.id, context.titleOf(chat)),
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('Disappearing messages'),
          subtitle: Text(lifetimeLabel(chat.disappearAfter)),
          enabled: !chat.isGroup || (chat.isAdmin && !chat.hasLeft),
          onTap: () => _pickLifetime(context),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Photos and places'),
          subtitle: Text(shared == 1 ? '1 item' : '$shared items'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push<void>(SharedMediaPage(chatId: chat.id)),
        ),
      ],
    );
  }
}

class _DangerZone extends StatelessWidget {
  const _DangerZone(this.chat);

  final Conversation chat;

  Future<void> _clear(BuildContext context) async {
    final cubit = context.read<MessengerCubit>();
    if (await context.confirm(
      title: 'Clear history?',
      message: 'Every message is removed for you. This cannot be undone.',
      action: 'Clear',
    )) {
      cubit.clearHistory(chat.id);
    }
  }

  Future<void> _leave(BuildContext context) async {
    final cubit = context.read<MessengerCubit>();
    final name = context.myFirstName;
    if (await context.confirm(
      title: 'Leave ${chat.title}?',
      message: chat.adminIds.length == 1 && chat.isAdmin
          ? 'You are the only admin. The longest-standing member takes over.'
          : 'You keep the history but get no new messages.',
      action: 'Leave',
    )) {
      cubit.changeGroup(chat.id, (c) => c.leave(), '$name left');
    }
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.read<SafetyCubit>();
    final person = chat.isGroup ? null : chat.memberIds.first;
    final name = context.titleOf(chat);
    final blocked = person != null && safety.isBlocked(person);
    return SettingsSection(
      title: 'Privacy',
      children: [
        ListTile(
          leading: const Icon(Icons.cleaning_services_outlined),
          title: const Text('Clear history'),
          enabled: chat.messages.isNotEmpty,
          onTap: () => _clear(context),
        ),
        if (person != null)
          ListTile(
            leading: const Icon(Icons.block_rounded),
            title: Text(blocked ? 'Unblock $name' : 'Block $name'),
            textColor: blocked ? null : context.colors.error,
            iconColor: blocked ? null : context.colors.error,
            onTap: () => blocked
                ? safety.unblock(person)
                : confirmBlock(context, person, name),
          ),
        ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: Text('Report $name'),
          textColor: context.colors.error,
          iconColor: context.colors.error,
          onTap: () => context.push<void>(
            ReportPage(
              targetId: person ?? chat.id,
              targetName: name,
              blockId: person,
              blockName: person == null ? null : name,
            ),
          ),
        ),
        if (chat.isGroup && !chat.hasLeft)
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Leave group'),
            textColor: context.colors.error,
            iconColor: context.colors.error,
            onTap: () => _leave(context),
          ),
      ],
    );
  }
}
