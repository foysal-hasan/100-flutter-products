import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../cubits/messenger_cubit.dart';
import '../pages/contact_page.dart';
import '../pages/new_chat_page.dart';
import '../safety/safety_cubit.dart';
import 'chat_avatar.dart';
import 'names.dart';

/// Member list of a group with admin controls.
class GroupMembers extends StatelessWidget {
  const GroupMembers({super.key, required this.chat});

  final Conversation chat;

  Future<void> _add(BuildContext context) async {
    final ids = await context.push<List<String>>(
      NewChatPage(addTo: chat.memberIds.toSet()),
    );
    if (ids == null || ids.isEmpty || !context.mounted) return;
    final names = ids.map(context.nameOf).join(', ');
    final done = context.read<MessengerCubit>().changeGroup(
      chat.id,
      (c) => c.addMembers(ids),
      '${context.myFirstName} added $names',
    );
    if (!done) {
      context.toast('A group can have ${Conversation.maxMembers} members');
    }
  }

  @override
  Widget build(BuildContext context) => SettingsSection(
    title: 'Members (${chat.memberIds.length + (chat.hasLeft ? 0 : 1)})',
    children: [
      if (chat.isAdmin && !chat.hasLeft)
        ListTile(
          leading: CircleAvatar(
            backgroundColor: context.colors.primary.withValues(alpha: 0.12),
            child: Icon(
              Icons.person_add_alt_rounded,
              color: context.colors.primary,
            ),
          ),
          title: const Text('Add people'),
          onTap: () => _add(context),
        ),
      if (!chat.hasLeft)
        ListTile(
          leading: Avatar(context.myName, size: 40),
          title: const Text('You'),
          trailing: chat.isAdmin ? const Pill('Admin') : null,
        ),
      for (final id in chat.memberIds) _MemberTile(chat: chat, id: id),
    ],
  );
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.chat, required this.id});

  final Conversation chat;
  final String id;

  Future<void> _manage(BuildContext context) async {
    final cubit = context.read<MessengerCubit>();
    final name = context.nameOf(id);
    final actor = context.myFirstName;
    final isAdmin = chat.adminIds.contains(id);
    final run = await context.sheet<VoidCallback>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: sheet.text.titleLarge),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline_rounded),
            title: const Text('View contact'),
            onTap: () =>
                sheet.pop(() => context.push<void>(ContactPage(id: id))),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.admin_panel_settings_outlined),
            title: Text(isAdmin ? 'Remove as admin' : 'Make admin'),
            onTap: () => sheet.pop(
              () => cubit.changeGroup(
                chat.id,
                (c) => c.toggleAdmin(id),
                isAdmin ? '$name is no longer admin' : '$name is now admin',
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_remove_outlined),
            title: const Text('Remove from group'),
            textColor: sheet.colors.error,
            iconColor: sheet.colors.error,
            onTap: () => sheet.pop(
              () => cubit.changeGroup(
                chat.id,
                (c) => c.removeMember(id),
                '$actor removed $name',
              ),
            ),
          ),
        ],
      ),
    );
    if (context.mounted) run?.call();
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: PersonAvatar(id, size: 40),
    title: Text(context.nameOf(id)),
    subtitle: context.read<SafetyCubit>().isBlocked(id)
        ? const Text('Blocked. You do not see their messages.')
        : Text(
            context.contactOf(id)?.about ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
    trailing: chat.adminIds.contains(id) ? const Pill('Admin') : null,
    onTap: () => chat.isAdmin && !chat.hasLeft
        ? _manage(context)
        : context.push<void>(ContactPage(id: id)),
  );
}
