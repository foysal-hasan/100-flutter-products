import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';
import 'contact_form_page.dart';
import 'conversation_page.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.id});

  final String id;

  void _message(BuildContext context) => context.push<void>(
    ConversationPage(id: context.read<MessengerCubit>().openDirect(id)),
  );

  void _remove(BuildContext context, Contact contact) {
    final cubit = context.read<CollectionCubit<Contact>>();
    final messenger = ScaffoldMessenger.of(context);
    // The record stays so that existing chats keep a name.
    cubit.update(contact.copyWith(isSaved: false, isFavorite: false));
    context.pop();
    showUndo(
      messenger,
      '${contact.displayName} removed from contacts',
      () => cubit.update(contact),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<CollectionCubit<Contact>>();
    final safety = context.watch<SafetyCubit>();
    final contact = contacts.byId(id);
    if (contact == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This contact is no longer available',
        ),
      );
    }
    final blocked = safety.isBlocked(id);
    final groups = context
        .watch<MessengerCubit>()
        .items
        .where((c) => c.isGroup && !c.hasLeft && c.memberIds.contains(id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: contact.isFavorite ? 'Remove favourite' : 'Favourite',
            onPressed: () => contacts.update(
              contact.copyWith(isFavorite: !contact.isFavorite, isSaved: true),
            ),
            icon: Icon(
              contact.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Edit contact',
            onPressed: () =>
                context.push<void>(ContactFormPage(contact: contact)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Center(child: PersonAvatar(id, size: 104)),
          const SizedBox(height: 14),
          Text(
            contact.displayName,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${contact.nickname.isEmpty ? '' : '${contact.name}  ·  '}'
            '@${contact.handle}  ·  ${presenceOf(contact)}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: blocked ? null : () => _message(context),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                  label: const Text('Message'),
                ),
              ),
              if (!contact.isSaved)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        contacts.update(contact.copyWith(isSaved: true)),
                    child: const Text('Add contact'),
                  ),
                ),
            ],
          ),
          if (contact.about.isNotEmpty || contact.note.isNotEmpty)
            SettingsSection(
              title: 'About',
              children: [
                if (contact.about.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.format_quote_rounded),
                    title: Text(contact.about),
                  ),
                if (contact.note.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.sticky_note_2_outlined),
                    title: Text(contact.note),
                    subtitle: const Text('Private note'),
                  ),
              ],
            ),
          if (groups.isNotEmpty)
            SettingsSection(
              title: 'Groups in common',
              children: [for (final group in groups) _GroupTile(group)],
            ),
          SettingsSection(
            title: 'Privacy',
            children: [
              if (contact.isSaved)
                ListTile(
                  leading: const Icon(Icons.person_remove_outlined),
                  title: const Text('Remove from contacts'),
                  onTap: () => _remove(context, contact),
                ),
              ListTile(
                leading: const Icon(Icons.block_rounded),
                title: Text(blocked ? 'Unblock' : 'Block'),
                textColor: blocked ? null : context.colors.error,
                iconColor: blocked ? null : context.colors.error,
                onTap: () => blocked
                    ? safety.unblock(id)
                    : confirmBlock(context, id, contact.displayName),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report'),
                textColor: context.colors.error,
                iconColor: context.colors.error,
                onTap: () => context.push<void>(
                  ReportPage(
                    targetId: id,
                    targetName: contact.displayName,
                    blockId: id,
                    blockName: contact.displayName,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile(this.group);

  final Conversation group;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ChatAvatar(group, size: 40),
    title: Text(group.title),
    subtitle: Text('${group.memberIds.length + 1} members'),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(ConversationPage(id: group.id)),
  );
}
