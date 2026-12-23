import 'package:cinelog/core/core.dart';

import '../../domain/film_list.dart';
import '../film_context.dart';
import '../widgets/list_card.dart';
import '../widgets/list_form.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lists = context.all<FilmList>();
    void create() => context.sheet<void>((_) => const ListForm());
    return Scaffold(
      appBar: AppBar(title: const Text('Lists')),
      floatingActionButton: lists.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: create,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New list'),
            ),
      body: lists.isEmpty
          ? EmptyState(
              icon: Icons.format_list_numbered_rounded,
              title: 'No lists yet',
              message: 'Rank your favourites or plan a marathon.',
              actionLabel: 'Create a list',
              onAction: create,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [for (final list in lists) ListCard(list)],
            ),
    );
  }
}
