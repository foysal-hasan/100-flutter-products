import 'package:calcify/core/core.dart';

import '../../domain/formula.dart';
import '../widgets/shared.dart';
import 'base_page.dart';
import 'dates_page.dart';
import 'formula_page.dart';
import 'formulas_page.dart';
import 'graph_page.dart';
import 'loan_page.dart';
import 'quadratic_page.dart';
import 'sale_page.dart';
import 'savings_page.dart';
import 'statistics_page.dart';
import 'tip_page.dart';

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  static const _money = [
    ('Tip and split', Icons.restaurant_rounded, TipPage()),
    ('Loan', Icons.account_balance_rounded, LoanPage()),
    ('Savings', Icons.savings_rounded, SavingsPage()),
    ('Sale price', Icons.sell_rounded, SalePage()),
  ];
  static const _maths = [
    ('Quadratic', Icons.superscript_rounded, QuadraticPage()),
    ('Statistics', Icons.bar_chart_rounded, StatisticsPage()),
    ('Number bases', Icons.memory_rounded, BasePage()),
    ('Dates', Icons.date_range_rounded, DatesPage()),
  ];

  @override
  Widget build(BuildContext context) {
    final favourites = context
        .watch<CollectionCubit<Formula>>()
        .items
        .where((f) => f.isFavourite)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const _GraphCard(),
          SectionHeader(
            'Formulas',
            actionLabel: 'See all',
            onAction: () => context.push<void>(const FormulasPage()),
          ),
          if (favourites.isEmpty)
            const AppCard(child: Text('Star a formula to keep it here.')),
          for (final formula in favourites)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FormulaRow(formula),
            ),
          const SectionHeader('Money'),
          const _ToolGrid(_money),
          const SectionHeader('Maths and time'),
          const _ToolGrid(_maths),
        ],
      ),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid(this.tools);

  final List<(String, IconData, Widget)> tools;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisExtent: 72,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
    ),
    children: [
      for (final (name, icon, page) in tools)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          onTap: () => context.push<void>(page),
          child: Row(
            children: [
              IconBadge(icon, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Text(name, maxLines: 2, style: context.text.titleSmall),
              ),
            ],
          ),
        ),
    ],
  );
}

class _GraphCard extends StatelessWidget {
  const _GraphCard();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onPrimary;
    return AppCard(
      color: context.colors.primary,
      padding: const EdgeInsets.all(18),
      onTap: () => context.push<void>(const GraphPage()),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Graph',
                  style: context.text.headlineSmall?.copyWith(color: color),
                ),
                Text(
                  'Plot functions, find zeros and crossings',
                  style: context.text.bodyMedium?.copyWith(color: color),
                ),
              ],
            ),
          ),
          Icon(Icons.show_chart_rounded, size: 52, color: color),
        ],
      ),
    );
  }
}

class FormulaRow extends StatelessWidget {
  const FormulaRow(this.formula, {super.key});

  final Formula formula;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
    onTap: () => context.push<void>(FormulaPage(id: formula.id)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formula.name, style: context.text.titleSmall),
              Text(
                formula.expression,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium
                    ?.copyWith(color: context.colors.onSurfaceVariant)
                    .maths,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: formula.isFavourite ? 'Remove star' : 'Add star',
          onPressed: () => context.read<CollectionCubit<Formula>>().update(
            formula.copyWith(isFavourite: !formula.isFavourite),
          ),
          icon: Icon(
            formula.isFavourite
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: formula.isFavourite ? context.colors.primary : null,
          ),
        ),
      ],
    ),
  );
}
