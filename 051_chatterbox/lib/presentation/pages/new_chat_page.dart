import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';
import 'contact_form_page.dart';
import 'conversation_page.dart';
import 'group_form_page.dart';

/// Picks people for a new chat, or for the existing group [addTo].
class NewChatPage extends StatefulWidget {
  const NewChatPage({super.key, this.addTo});

  /// Current members, when adding to a group. Pops with the picked ids.
  final Set<String>? addTo;

  @override
  State<NewChatPage> createState() => _NewChatPageState();
}

class _NewChatPageState extends State<NewChatPage> {
  final _picked = <String>[];
  var _query = '';

  void _continue() {
    if (widget.addTo != null) {
      context.pop(_picked);
    } else if (_picked.length == 1) {
      final id = context.read<MessengerCubit>().openDirect(_picked.single);
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => ConversationPage(id: id)),
      );
    } else {
      context.push<void>(GroupFormPage(memberIds: [..._picked]));
    }
  }

  void _toggle(String id) => setState(
    () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
  );

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    final limit = Conversation.maxMembers - 1 - (widget.addTo?.length ?? 0);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.addTo == null ? 'New chat' : 'Add people'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push<void>(const ContactFormPage()),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('New contact'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _picked.isEmpty || _picked.length > limit
                ? null
                : _continue,
            child: Text(
              widget.addTo != null
                  ? 'Add ${_picked.isEmpty ? 'people' : _picked.length}'
                  : _picked.length > 1
                  ? 'Continue with ${_picked.length} people'
                  : 'Start chat',
            ),
          ),
        ),
      ),
      body: CollectionView<Contact>(
        builder: (context, all) {
          final contacts = sortContacts(
            all.where(
              (c) =>
                  c.isSaved &&
                  c.matches(_query) &&
                  !safety.isBlocked(c.id) &&
                  !(widget.addTo?.contains(c.id) ?? false),
            ),
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: SearchField(
                  hint: 'Name or username',
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (_picked.isNotEmpty)
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final id in _picked)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InputChip(
                            label: Text(context.nameOf(id).split(' ').first),
                            onDeleted: () => _toggle(id),
                          ),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: contacts.isEmpty
                    ? const EmptyState(
                        icon: Icons.person_search_outlined,
                        title: 'Nobody found',
                        message: 'Check the spelling or add a new contact.',
                      )
                    : ListView.builder(
                        itemCount: contacts.length,
                        itemBuilder: (context, i) {
                          final c = contacts[i];
                          return CheckboxListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            value: _picked.contains(c.id),
                            secondary: PersonAvatar(c.id),
                            title: Text(c.displayName),
                            subtitle: Text(
                              c.about.isEmpty ? '@${c.handle}' : c.about,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onChanged: (_) => _toggle(c.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
