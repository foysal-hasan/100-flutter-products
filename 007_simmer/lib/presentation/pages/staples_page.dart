import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';

/// Ingredients that are always at home and never go on the shopping list.
class StaplesPage extends StatefulWidget {
  const StaplesPage({super.key});

  @override
  State<StaplesPage> createState() => _StaplesPageState();
}

class _StaplesPageState extends State<StaplesPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final staples = context.watch<PreferencesCubit>().state.staples;
    final cubit = context.read<PreferencesCubit>();
    final names =
        {
              ...staples,
              for (final r in context.watch<CollectionCubit<Recipe>>().items)
                for (final i in r.ingredients) i.name,
            }
            .where((n) => n.toLowerCase().contains(_query.trim().toLowerCase()))
            .toList()
          ..sort((a, b) {
            final order =
                (staples.contains(a) ? 0 : 1) - (staples.contains(b) ? 0 : 1);
            return order != 0 ? order : a.compareTo(b);
          });
    return Scaffold(
      appBar: AppBar(title: const Text('Staples')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Text(
            'Always in the cupboard. Simmer leaves these off the shopping '
            'list and never counts them as missing.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          SearchField(
            hint: 'Find an ingredient',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: Gap.md),
          for (final name in names)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(name),
              value: staples.contains(name),
              onChanged: (_) => cubit.toggleStaple(name),
            ),
          if (names.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Not used in any recipe',
            ),
        ],
      ),
    );
  }
}
