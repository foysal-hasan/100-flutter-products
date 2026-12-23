import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

class MoveSheet extends StatelessWidget {
  const MoveSheet({super.key, required this.trip, required this.item});

  static const wear = '#wear';

  final Trip trip;
  final PackItem item;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Move ${item.name.toLowerCase()}', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final bag in trip.luggage.where((l) => l.id != item.luggageId))
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(bagIcon(bag.kind), color: context.colors.primary),
          title: Text(bag.name),
          subtitle: Text('${context.unit.large(trip.spareOf(bag))} spare'),
          onTap: () => context.pop(bag.id),
        ),
      if (item.category == ItemCategory.clothing)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.directions_walk_rounded,
            color: context.colors.primary,
          ),
          title: const Text('Wear it on the way'),
          onTap: () => context.pop(wear),
        ),
    ],
  );
}
