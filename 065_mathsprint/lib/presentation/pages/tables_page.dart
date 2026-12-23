import 'package:mathsprint/core/core.dart';

import '../../domain/facts.dart';
import '../train_context.dart';
import '../widgets/player_button.dart';
import '../widgets/style.dart';
import 'table_page.dart';

/// Heat map of all times-table facts from 2 × 2 to 12 × 12.
class TablesPage extends StatelessWidget {
  const TablesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final book = context.watchFacts;
    final trouble = book.troubleSpots();
    final fast = book.count(FactState.fast);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Times tables'),
        actions: const [PlayerButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text.rich(
            TextSpan(
              text: '$fast',
              style: context.text.displaySmall?.copyWith(color: goodGreen),
              children: [
                TextSpan(
                  text: '  of ${book.all.length} facts are fast',
                  style: context.text.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Grid(book: book),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final state in FactState.values.reversed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: factColor(context, state),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Text(state.label, style: context.text.bodySmall),
                  ],
                ),
            ],
          ),
          const SectionHeader('Trouble spots'),
          if (trouble.isEmpty)
            Text(
              'None. Sprint through multiplication or division to fill the '
              'map.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final fact in trouble)
                  ActionChip(
                    label: Text('${fact.a} × ${fact.b}'),
                    onPressed: () => context.sheet<void>(
                      (_) => FactSheet(a: fact.a, b: fact.b),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => context.startFacts('Trouble spots', trouble),
              child: Text('Practise these ${trouble.length}'),
            ),
          ],
          const SectionHeader('One table at a time'),
          for (var n = 2; n <= 12; n++) _TableRow(n: n, facts: book.table(n)),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.book});

  final FactBook book;

  @override
  Widget build(BuildContext context) {
    final head = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      spacing: 3,
      children: [
        Row(
          spacing: 3,
          children: [
            const SizedBox(width: 22),
            for (var b = 2; b <= 12; b++)
              Expanded(
                child: Center(child: Text('$b', style: head)),
              ),
          ],
        ),
        for (var a = 2; a <= 12; a++)
          Row(
            spacing: 3,
            children: [
              SizedBox(width: 22, child: Text('$a', style: head)),
              for (var b = 2; b <= 12; b++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _Cell(fact: book.of(a, b), a: a, b: b),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.fact, required this.a, required this.b});

  final FactStats fact;
  final int a;
  final int b;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$a times $b, ${fact.state.label}',
    child: Material(
      color: factColor(context, fact.state),
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => context.sheet<void>((_) => FactSheet(a: a, b: b)),
      ),
    ),
  );
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.n, required this.facts});

  final int n;
  final List<FactStats> facts;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => context.push<void>(TablePage(n: n)),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(
            width: 44,
            child: Text('× $n', style: context.text.titleLarge),
          ),
          Expanded(
            child: Row(
              spacing: 3,
              children: [
                for (final fact in facts)
                  Expanded(
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: factColor(context, fact.state),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
