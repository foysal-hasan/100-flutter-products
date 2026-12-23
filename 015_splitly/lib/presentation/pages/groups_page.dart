import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/group_card.dart';
import 'group_form_page.dart';
import 'search_page.dart';
import 'splitly_settings_page.dart';

enum _Filter {
  all('All'),
  owed('You are owed'),
  owing('You owe'),
  settled('Settled');

  const _Filter(this.label);

  final String label;
}

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  _Filter _filter = _Filter.all;

  bool _matches(Group g, TabBook book) => switch (_filter) {
    _Filter.all => true,
    _Filter.owed => book.myBalanceIn(g) > 0,
    _Filter.owing => book.myBalanceIn(g) < 0,
    _Filter.settled => book.myBalanceIn(g) == 0,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Splitly'),
      actions: [
        IconButton(
          tooltip: 'Search expenses',
          onPressed: () => context.push<void>(const SearchPage()),
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          tooltip: 'New group',
          onPressed: () => context.push<void>(const GroupFormPage()),
          icon: const Icon(Icons.group_add_outlined),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const SplitlySettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Group>(
      empty: EmptyState(
        icon: Icons.groups_outlined,
        title: 'Create your first group',
        message:
            'A trip, a flat or Friday football: add people and share '
            'costs.',
        actionLabel: 'New group',
        onAction: () => context.push<void>(const GroupFormPage()),
      ),
      builder: (context, all) {
        final book = context.watchBook();
        final active = all.where((g) => !g.isArchived);
        final visible = active.where((g) => _matches(g, book)).toList();
        final archived = context.watchPreferences().showsArchived
            ? all.where((g) => g.isArchived).toList()
            : const <Group>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            TotalsCard(book),
            const SizedBox(height: Gap.lg),
            ChoiceChips<_Filter>(
              values: _Filter.values,
              labelOf: (f) => f.label,
              selected: _filter,
              onSelected: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: Gap.lg),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'No group here',
                message: 'No active group matches this filter.',
                actionLabel: 'Show all',
                onAction: () => setState(() => _filter = _Filter.all),
              ),
            for (final g in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: GroupCard(g, book: book),
              ),
            if (archived.isNotEmpty) ...[
              const SectionHeader('Archived'),
              for (final g in archived)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: Opacity(opacity: 0.7, child: GroupCard(g, book: book)),
                ),
            ] else if (all.length > active.length)
              Padding(
                padding: const EdgeInsets.only(top: Gap.sm),
                child: Muted(
                  '${all.length - active.length} archived, shown in Settings',
                  align: TextAlign.center,
                ),
              ),
          ],
        );
      },
    ),
  );
}
