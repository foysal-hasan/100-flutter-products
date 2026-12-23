import 'package:artfolio/core/core.dart';

import '../../domain/recipe.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';

/// The current recipe among eight relatives. Tap one to breed again from it.
class VariationsPage extends StatefulWidget {
  const VariationsPage({super.key});

  @override
  State<VariationsPage> createState() => _VariationsPageState();
}

class _VariationsPageState extends State<VariationsPage> {
  late final List<ArtRecipe> _trail = [
    context.read<StudioCubit>().state.recipe,
  ];

  @override
  Widget build(BuildContext context) {
    final current = _trail.last;
    final relatives = current.variations();
    final grid = [...relatives.take(4), current, ...relatives.skip(4)];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Variations'),
        actions: [
          IconButton(
            tooltip: 'Previous generation',
            onPressed: _trail.length > 1
                ? () => setState(_trail.removeLast)
                : null,
            icon: const Icon(Icons.undo_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: () {
              context.read<StudioCubit>().apply(current);
              context.pop<void>();
            },
            child: const Text('Use the centre one'),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tap a relative to grow the next set from it. '
              'Generation ${_trail.length}.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (var row = 0; row < 3; row++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = row * 3; i < row * 3 + 3; i++)
                        Expanded(
                          child: Semantics(
                            button: i != 4,
                            label: i == 4 ? 'Current' : 'Variation ${i + 1}',
                            child: GestureDetector(
                              key: ValueKey('variation_$i'),
                              onTap: i == 4
                                  ? null
                                  : () => setState(() => _trail.add(grid[i])),
                              child: Container(
                                foregroundDecoration: i == 4
                                    ? BoxDecoration(
                                        border: Border.all(
                                          color: context.colors.tertiary,
                                          width: 4,
                                        ),
                                      )
                                    : null,
                                child: ArtCanvas(grid[i]),
                              ),
                            ),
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
