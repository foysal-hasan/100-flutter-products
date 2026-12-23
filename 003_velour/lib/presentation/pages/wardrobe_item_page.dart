import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/look.dart';
import '../../domain/wardrobe.dart';
import '../house_desk.dart';
import '../widgets/garment_art.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_card.dart';
import 'garment_page.dart';

/// One owned piece: cost per wear, history and looks.
class WardrobeItemPage extends StatelessWidget {
  const WardrobeItemPage({super.key, required this.itemId});

  final String itemId;

  Future<void> _logWear(BuildContext context) async {
    final wears = context.read<CollectionCubit<Wear>>();
    final wear = Wear(
      id: newId(),
      itemId: itemId,
      day: DateTime.now().dateOnly,
    );
    if (!await wears.add(wear) || !context.mounted) return;
    showUndo(context, 'Worn today', () => wears.remove(wear.id));
  }

  /// Wears per month for the last six months, oldest first.
  static List<ChartPoint> _months(List<DateTime> wears, DateTime now) => [
    for (var back = 5; back >= 0; back--)
      () {
        final month = DateTime(now.year, now.month - back);
        final count = wears
            .where((d) => d.year == month.year && d.month == month.month)
            .length;
        return ChartPoint(Fmt.pattern('MMM', month), count.toDouble());
      }(),
  ];

  @override
  Widget build(BuildContext context) {
    final item = watchWardrobe(
      context,
    ).where((i) => i.id == itemId).firstOrNull;
    final piece = context.watch<CollectionCubit<Garment>>().byId(
      item?.line.garmentId ?? '',
    );
    if (item == null || piece == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.checkroom_outlined,
          title: 'No longer in your wardrobe',
        ),
      );
    }
    final now = DateTime.now();
    final wornToday = item.wears.any((d) => d.isSameDay(now));
    final looks = context
        .watch<CollectionCubit<Look>>()
        .items
        .where(
          (l) => l.pieces.values.any(
            (p) => WardrobeItem.idFor(p.garmentId, p.colour) == item.id,
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => context.push<void>(
              GarmentPage(garmentId: piece.id, colour: item.line.colour),
            ),
            child: const Text('View in shop'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            height: 260,
            color: paper,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: GarmentArt(
              cut: piece.cut,
              colour: Color(piece.colourValue(item.line.colour)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(piece.name, style: context.text.headlineMedium),
                Text(
                  '${item.line.variant}, yours since ${Fmt.date(item.since)}',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.xl),
                Row(
                  children: [
                    for (final (value, label) in [
                      (Fmt.money(item.costPerWear), 'per wear'),
                      ('${item.wears.length}', 'wears'),
                      (Fmt.money(item.paid, decimals: 0), 'paid'),
                    ])
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              child: Text(
                                value,
                                style: context.text.titleLarge,
                              ),
                            ),
                            Text(label, style: context.text.bodyMedium),
                          ],
                        ),
                      ),
                  ],
                ),
                const ChapterTitle('Last six months'),
                BarChart(
                  height: 120,
                  color: context.colors.tertiary,
                  points: _months(item.wears, now),
                  format: (value) => value.toStringAsFixed(0),
                ),
                if (looks.isNotEmpty) ...[
                  const ChapterTitle('In your looks'),
                  SizedBox(
                    height: 236,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: looks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) =>
                          SizedBox(width: 156, child: LookCard(looks[index])),
                    ),
                  ),
                ],
                ChapterTitle('Caring for ${piece.fabric.toLowerCase()}'),
                for (final rule in piece.care)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(rule, style: context.text.bodyLarge),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: wornToday ? null : () => _logWear(context),
          child: Text(wornToday ? 'Worn today' : 'I wore it today'),
        ),
      ),
    );
  }
}
