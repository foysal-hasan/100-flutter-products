import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';
import '../widgets/contact_form.dart';
import 'person_page.dart';

class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('People')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'person_add',
      onPressed: () => context.sheet<void>((_) => const ContactForm()),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('Add person'),
    ),
    body: CollectionView<Contact>(
      builder: (context, contacts) {
        final query = _query.trim().toLowerCase();
        final shown =
            contacts
                .where(
                  (c) => '${c.name} ${c.role} ${c.email}'
                      .toLowerCase()
                      .contains(query),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SearchField(
              hint: 'Search people',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              const EmptyState(
                icon: Icons.person_search_rounded,
                title: 'Nobody found',
              )
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, c) in shown.indexed) ...[
                      if (i > 0) const Divider(indent: 72),
                      ListTile(
                        leading: Avatar(c.name, size: 42),
                        title: Text(c.name),
                        subtitle: Text(
                          c.role.isEmpty ? c.email : c.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.push<void>(PersonPage(contactId: c.id)),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}
