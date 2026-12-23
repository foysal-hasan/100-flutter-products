import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../../domain/home_access.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import '../widgets/finish_picker.dart';
import '../widgets/home_widgets.dart';
import '../widgets/plan_sheet.dart';
import '../widgets/room_scene.dart';
import 'access_page.dart';
import 'cart_page.dart';
import 'samples_page.dart';

class FurniturePage extends StatefulWidget {
  const FurniturePage({super.key, required this.furnitureId, this.finish});

  final String furnitureId;
  final String? finish;

  @override
  State<FurniturePage> createState() => _FurniturePageState();
}

class _FurniturePageState extends State<FurniturePage> {
  late String? _finish = widget.finish;

  Future<void> _add(Furniture piece, String finish) async {
    final isAdded = await context.read<CartCubit>().addLine(
      lineFor(piece, finish),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(isAdded ? 'Added to cart' : 'That is the most we sell'),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () {
              if (mounted) context.push<void>(const CartPage());
            },
          ),
        ),
      );
  }

  Future<void> _plan(Furniture piece, String finish) =>
      context.sheet<void>((_) => PlanSheet(piece: piece, finish: finish));

  @override
  Widget build(BuildContext context) {
    final piece = context.watch<CollectionCubit<Furniture>>().byId(
      widget.furnitureId,
    );
    if (piece == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.chair_outlined,
          title: 'We no longer make this piece',
        ),
      );
    }
    final units = context.watch<PreferencesCubit>().state;
    final finish = _finish ?? piece.finishes.keys.first;
    final plans = context.watch<CollectionCubit<RoomPlan>>().items;
    final inPlans = plans
        .where((p) => p.placements.any((i) => i.furnitureId == piece.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(piece.kind.label),
        actions: [
          SaveButton(furnitureId: piece.id),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SizedBox(
            height: 280,
            child: RoomScene([piece], finishes: {piece.id: finish}, radius: 28),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: Text(piece.name, style: context.text.headlineSmall),
              ),
              Text(
                Fmt.money(piece.price, decimals: 0),
                style: context.text.headlineSmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(piece.description, style: context.text.bodyLarge),
          const SizedBox(height: Gap.xl),
          FinishPicker(
            piece: piece,
            selected: finish,
            onSelected: (value) => setState(() => _finish = value),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => context.push<void>(const SamplesPage()),
              child: Text(
                'Order a free ${piece.material.toLowerCase()} sample',
              ),
            ),
          ),
          const SizedBox(height: Gap.sm),
          _FitCard(piece),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => _plan(piece, finish),
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(
                  Icons.space_dashboard_outlined,
                  color: context.colors.primary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Try it in a room', style: context.text.titleSmall),
                      Text(
                        inPlans.isEmpty
                            ? 'Place it on your floor plan at real size'
                            : 'Already in ${inPlans.map((p) => p.name.toLowerCase()).join(' and ')}',
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SectionHeader('Details'),
          InfoRow(
            piece.kind.isFlat ? 'Width x length' : 'Width x depth x height',
            units.size([
              piece.widthCm,
              piece.depthCm,
              if (!piece.kind.isFlat) piece.heightCm,
            ]),
          ),
          InfoRow('Material', piece.material),
          InfoRow('Weight', '${piece.weightKg} kg'),
          InfoRow('Availability', leadLabel(piece.leadDays)),
          InfoRow(
            'Assembly',
            piece.assemblyMinutes == 0
                ? 'Arrives built'
                : 'About ${piece.assemblyMinutes} minutes',
          ),
          InfoRow(
            'Boxes',
            piece.parcels
                .map((p) => units.size([p.length, p.width, p.height]))
                .join('\n'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => _add(piece, finish),
          child: Text('Add in ${finish.toLowerCase()}'),
        ),
      ),
    );
  }
}

/// Says whether the boxes reach the room.
class _FitCard extends StatelessWidget {
  const _FitCard(this.piece);

  final Furniture piece;

  @override
  Widget build(BuildContext context) {
    final access = context
        .watch<CollectionCubit<HomeAccess>>()
        .items
        .firstOrNull;
    final check = access?.check(piece.parcels);
    final (icon, color) = switch (check?.verdict) {
      FitVerdict.fits => (Icons.check_circle_rounded, context.colors.tertiary),
      FitVerdict.tight => (Icons.error_rounded, const Color(0xFFC98A1B)),
      FitVerdict.blocked => (Icons.cancel_rounded, context.colors.error),
      null => (Icons.door_front_door_outlined, context.colors.primary),
    };
    return AppCard(
      onTap: () => context.push<void>(const AccessPage()),
      child: Row(
        spacing: Gap.md,
        children: [
          Icon(icon, color: color),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  check?.verdict.label ?? 'Will it fit through your door?',
                  style: context.text.titleSmall,
                ),
                Text(
                  check?.reason ?? 'Tell us about your door and stairs',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
