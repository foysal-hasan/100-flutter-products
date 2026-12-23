import 'package:splitly/core/core.dart';

import '../../domain/people.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/friend_sheet.dart';
import 'friend_page.dart';

/// Everyone the user shares costs with and the balance across all groups.
class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Friends'),
      actions: [
        IconButton(
          tooltip: 'New person',
          onPressed: () => context.sheet<String>((_) => const FriendSheet()),
          icon: const Icon(Icons.person_add_alt_1_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Person>(
      empty: EmptyState(
        icon: Icons.person_add_alt_1_outlined,
        title: 'Nobody here yet',
        message: 'Add the people you share costs with.',
        actionLabel: 'Add a person',
        onAction: () => context.sheet<String>((_) => const FriendSheet()),
      ),
      builder: (context, people) {
        final book = context.watchBook();
        final visible = people
            .where(
              (p) => '${p.name} ${p.contact}'.toLowerCase().contains(
                _query.trim().toLowerCase(),
              ),
            )
            .toList();
        final open = [
          for (final p in visible)
            if (book.balanceWith(p.id).isNotEmpty) p,
        ];
        final settled = [
          for (final p in visible)
            if (!open.contains(p)) p,
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search people',
              onChanged: (v) => setState(() => _query = v),
            ),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.person_search_outlined,
                title: 'No matches',
                actionLabel: 'Clear search',
                onAction: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
            for (final (title, group) in [
              ('Open balances', open),
              ('Settled', settled),
            ])
              if (group.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 20, bottom: 4),
                ),
                for (final p in group) _FriendRow(p, book: book),
              ],
          ],
        );
      },
    ),
  );
}

class _FriendRow extends StatelessWidget {
  const _FriendRow(this.person, {required this.book});

  final Person person;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final balances = book.balanceWith(person.id);
    final groups = book.groups
        .where((g) => g.members.contains(person.id))
        .length;
    return InkWell(
      onTap: () => context.push<void>(FriendPage(personId: person.id)),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            PersonAvatar(person.id, book: book, size: 46),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Muted(
                    groups == 0
                        ? 'No shared group'
                        : '$groups shared ${groups == 1 ? 'group' : 'groups'}',
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final MapEntry(:key, :value) in balances.entries) ...[
                  Text(
                    '${value > 0 ? '+' : '-'}${key.format(value.abs())}',
                    style: context.text.titleSmall?.copyWith(
                      color: balanceColor(context, value),
                    ),
                  ),
                ],
                if (balances.isEmpty) const Muted('settled'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
