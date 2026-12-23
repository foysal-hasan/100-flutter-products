import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import 'room_scene.dart';

/// Catalogue list that places pieces into a room and says when they no longer
/// fit.
class PiecePicker extends StatefulWidget {
  const PiecePicker({super.key, required this.planId});

  final String planId;

  @override
  State<PiecePicker> createState() => _PiecePickerState();
}

class _PiecePickerState extends State<PiecePicker> {
  String _query = '';

  Future<void> _add(RoomPlan plan, Placement spot) async {
    final isAdded = await context.read<CollectionCubit<RoomPlan>>().update(
      plan.withPlacement(spot),
    );
    if (mounted && isAdded) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    final units = context.watch<PreferencesCubit>().state;
    final plan = context.watch<CollectionCubit<RoomPlan>>().byId(widget.planId);
    if (plan == null) return const SizedBox.shrink();
    final results = FurnitureFilter(
      query: _query,
    ).apply(catalog.values.toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Add to ${plan.name.toLowerCase()}',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.md),
        SearchField(
          hint: 'Sofa, desk, oak',
          onChanged: (query) => setState(() => _query = query),
        ),
        const SizedBox(height: Gap.sm),
        if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.all(Gap.xl),
            child: Text('Nothing found', textAlign: TextAlign.center),
          ),
        for (final piece in results)
          () {
            final spot = plan.findSpot(
              piece,
              piece.finishes.keys.first,
              catalog,
              id: newId(),
            );
            return ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: spot != null,
              leading: ProductThumb(furnitureId: piece.id, size: 52),
              title: Text(piece.name),
              subtitle: Text(
                spot == null
                    ? 'No free spot left'
                    : units.size([piece.widthCm, piece.depthCm]),
              ),
              trailing: Text(Fmt.money(piece.price, decimals: 0)),
              onTap: spot == null ? null : () => _add(plan, spot),
            );
          }(),
      ],
    );
  }
}
