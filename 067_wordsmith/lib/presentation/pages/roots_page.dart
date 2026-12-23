import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';
import '../book_context.dart';
import 'root_page.dart';

class RootsPage extends StatefulWidget {
  const RootsPage({super.key});

  @override
  State<RootsPage> createState() => _RootsPageState();
}

class _RootsPageState extends State<RootsPage> {
  String? _language;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Scaffold(
      appBar: AppBar(title: const Text('Word roots')),
      body: CollectionView<Root>(
        empty: const EmptyState(
          icon: Icons.account_tree_outlined,
          title: 'No roots yet',
        ),
        builder: (context, roots) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Text(
              'Learn one root and a whole family of words opens up.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ChoiceChips<String?>(
              values: const [null, 'Latin', 'Greek'],
              selected: _language,
              labelOf: (l) => l ?? 'All',
              onSelected: (l) => setState(() => _language = l),
            ),
            const SizedBox(height: 8),
            for (final r in roots)
              if (_language == null || r.language == _language)
                InkWell(
                  onTap: () => context.push<void>(RootPage(rootId: r.id)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: context.colors.outlineVariant,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 122,
                          child: Text(r.form, style: context.text.titleLarge),
                        ),
                        Expanded(
                          child: Text(
                            r.meaning,
                            style: context.text.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        Text(
                          '${book.familyOf(r.id).length}',
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
