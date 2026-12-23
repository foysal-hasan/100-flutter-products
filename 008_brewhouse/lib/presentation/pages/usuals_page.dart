import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../../domain/usual.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/drink_art.dart';
import '../widgets/usual_sheet.dart';

class UsualsPage extends StatelessWidget {
  const UsualsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your usuals')),
    body: CollectionView<Usual>(
      empty: const EmptyState(
        icon: Icons.bookmark_add_outlined,
        title: 'No usuals yet',
        message: 'Set up a drink the way you like it, then tap the bookmark.',
      ),
      builder: (context, usuals) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        itemCount: usuals.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) => _UsualCard(usuals[i]),
      ),
    ),
  );
}

class _UsualCard extends StatelessWidget {
  const _UsualCard(this.usual);

  final Usual usual;

  @override
  Widget build(BuildContext context) {
    final item = context.select(
      (CollectionCubit<MenuItem> c) => c.byId(usual.itemId),
    );
    if (item == null) return const SizedBox.shrink();
    final line = BagLine(item: item, config: usual.config);
    final cubit = context.read<CollectionCubit<Usual>>();
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        spacing: Gap.md,
        children: [
          SizedBox(
            width: 96,
            height: 116,
            child: ItemArt(item, config: usual.config, radius: 16),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  usual.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  '${item.name}, ${line.summary.toLowerCase()}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        usd(line.unitPrice),
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rename ${usual.name}',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => context.sheet<void>(
                        (_) => UsualSheet(
                          item: item,
                          config: usual.config,
                          existing: usual,
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Delete ${usual.name}',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        cubit.remove(usual.id);
                        context.undoBar(
                          '${usual.name} deleted',
                          () => cubit.add(usual),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    ),
                    IconButton.filled(
                      tooltip: 'Add ${usual.name} to bag',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => context.addUsual(usual),
                      icon: const Icon(Icons.add_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
