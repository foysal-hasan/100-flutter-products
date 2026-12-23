import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';
import 'contact_form_page.dart';
import 'contact_page.dart';

class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          IconButton(
            tooltip: 'New contact',
            onPressed: () => context.push<void>(const ContactFormPage()),
            icon: const Icon(Icons.person_add_alt_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Contact>(
        builder: (context, all) {
          final people = sortContacts(
            all.where(
              (c) =>
                  c.isSaved &&
                  !safety.isBlocked(c.id) &&
                  c.matches(_search.text),
            ),
          );
          final favorites = people.where((c) => c.isFavorite).toList();
          final online = people
              .where((c) => c.isOnline && !c.isFavorite)
              .toList();
          final others = people
              .where((c) => !c.isOnline && !c.isFavorite)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              SearchField(
                hint: 'Name or username',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              if (people.isEmpty)
                EmptyState(
                  icon: Icons.person_search_outlined,
                  title: 'Nobody found',
                  actionLabel: _search.text.isEmpty ? null : 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              for (final (title, group) in [
                ('Favourites', favorites),
                ('Online now', online),
                ('Everyone else', others),
              ])
                if (group.isNotEmpty) ...[
                  SectionHeader(
                    title,
                    padding: const EdgeInsets.only(top: 20, bottom: 4),
                  ),
                  for (final c in group)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: PersonAvatar(c.id, size: 48),
                      title: Text(c.displayName),
                      subtitle: Text(
                        c.isOnline ? c.about : presenceOf(c),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => context.push<void>(ContactPage(id: c.id)),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}
