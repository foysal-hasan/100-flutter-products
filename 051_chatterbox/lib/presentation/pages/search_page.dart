import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/inbox.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/message_hit_tile.dart';
import '../widgets/names.dart';
import 'contact_page.dart';

/// Searches messages in every chat, or only in [chatId].
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.chatId, this.filter = SearchFilter.all});

  final String? chatId;
  final SearchFilter filter;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();
  late var _filter = widget.filter;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MessengerCubit>();
    final safety = context.watch<SafetyCubit>();
    final scope = widget.chatId == null
        ? cubit.items
        : cubit.items.where((c) => c.id == widget.chatId);
    final text = _query.text.trim();
    final idle = text.isEmpty && _filter == SearchFilter.all;
    final hits = idle
        ? const <MessageHit>[]
        : searchMessages(
            scope,
            now: DateTime.now(),
            query: text,
            filter: _filter,
            blocked: safety.isBlocked,
          );
    final people = widget.chatId != null || text.isEmpty
        ? const <Contact>[]
        : sortContacts(
            context.watch<CollectionCubit<Contact>>().items.where(
              (c) => c.matches(text) && !safety.isBlocked(c.id),
            ),
          ).take(4).toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: SearchField(
            controller: _query,
            hint: widget.chatId == null
                ? 'Messages and people'
                : 'Search this chat',
            onChanged: (_) => setState(() {}),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: [
          ChoiceChips<SearchFilter>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: SearchFilter.values,
            selected: _filter,
            labelOf: (f) => f.label,
            onSelected: (f) => setState(() => _filter = f),
          ),
          if (people.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                'People',
                padding: EdgeInsets.only(top: 20, bottom: 4),
              ),
            ),
            for (final c in people)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: PersonAvatar(c.id),
                title: Text(c.displayName),
                subtitle: Text('@${c.handle}'),
                onTap: () => context.push<void>(ContactPage(id: c.id)),
              ),
          ],
          if (idle)
            const EmptyState(
              icon: Icons.manage_search_rounded,
              title: 'Find anything you were sent',
              message: 'Type a word, or pick photos, places, polls or stars.',
            )
          else if (hits.isEmpty && people.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matches',
              message: 'Deleted and expired messages cannot be found.',
              actionLabel: 'Clear search',
              onAction: () => setState(() {
                _query.clear();
                _filter = SearchFilter.all;
              }),
            )
          else if (hits.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                hits.length == 1 ? '1 message' : '${hits.length} messages',
                padding: const EdgeInsets.only(top: 20, bottom: 4),
              ),
            ),
            for (final hit in hits)
              MessageHitTile(hit, title: context.titleOf(hit.chat)),
          ],
        ],
      ),
    );
  }
}
