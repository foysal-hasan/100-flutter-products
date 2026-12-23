import 'package:coinwise/core/core.dart';

import '../books_context.dart';
import '../widgets/bill_tile.dart';
import 'recurring_form_page.dart';

/// Bills and pay days that wait for a confirmation.
class DuePage extends StatelessWidget {
  const DuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final due = books.waiting(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Waiting for you')),
      body: due.isEmpty
          ? EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'All caught up',
              message: 'Nothing else is due today.',
              actionLabel: 'Done',
              onAction: () => context.pop<void>(),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: due.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
              itemBuilder: (context, i) => BillTile(
                due[i],
                books: books,
                onTap: () =>
                    context.push<void>(RecurringFormPage(rule: due[i])),
              ),
            ),
    );
  }
}
