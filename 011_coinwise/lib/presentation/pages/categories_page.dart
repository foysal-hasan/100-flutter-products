import 'package:coinwise/core/core.dart';

import '../../domain/category.dart';
import '../books_context.dart';
import '../widgets/category_icon.dart';
import 'category_form_page.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  bool _income = false;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final active = books.activeCategories(income: _income);
    final archived = books.categories
        .where((c) => c.isIncome == _income && c.isArchived)
        .toList();
    int uses(Category c) =>
        books.entries.where((e) => e.categoryId == c.id).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            tooltip: 'New category',
            onPressed: () =>
                context.push<void>(CategoryFormPage(isIncome: _income)),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Expenses')),
              ButtonSegment(value: true, label: Text('Income')),
            ],
            selected: {_income},
            onSelectionChanged: (v) => setState(() => _income = v.first),
          ),
          const SizedBox(height: Gap.sm),
          for (final c in active) _CategoryTile(c, uses: uses(c)),
          if (archived.isNotEmpty) ...[
            const SectionHeader('Archived'),
            for (final c in archived)
              Opacity(opacity: 0.6, child: _CategoryTile(c, uses: uses(c))),
          ],
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category, {required this.uses});

  final Category category;
  final int uses;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CategoryIcon(category),
    title: Text(category.name),
    subtitle: Text(
      uses == 0 ? 'Not used yet' : '$uses ${uses == 1 ? 'entry' : 'entries'}',
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(CategoryFormPage(category: category)),
  );
}
