import 'package:calcify/core/core.dart';

import '../../domain/formula.dart';
import 'formula_form.dart';
import 'tools_page.dart';

class FormulasPage extends StatefulWidget {
  const FormulasPage({super.key});

  @override
  State<FormulasPage> createState() => _FormulasPageState();
}

class _FormulasPageState extends State<FormulasPage> {
  final _query = TextEditingController();
  FormulaCategory? _category;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Formulas')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const FormulaFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New formula'),
    ),
    body: CollectionView<Formula>(
      builder: (context, all) {
        final q = _query.text.trim().toLowerCase();
        final formulas =
            all
                .where(
                  (f) =>
                      (_category == null || f.category == _category) &&
                      f.name.toLowerCase().contains(q),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SearchField(
                controller: _query,
                hint: 'Search formulas',
                onChanged: (_) => setState(() {}),
              ),
            ),
            ChoiceChips<FormulaCategory?>(
              values: const [null, ...FormulaCategory.values],
              selected: _category,
              labelOf: (c) => c?.label ?? 'All',
              onSelected: (c) => setState(() => _category = c),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            Expanded(
              child: formulas.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching formula',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _query.clear();
                        _category = null;
                      }),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                      itemCount: formulas.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => FormulaRow(formulas[i]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}
