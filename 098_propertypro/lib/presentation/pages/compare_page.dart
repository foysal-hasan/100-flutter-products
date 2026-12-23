import 'package:propertypro/core/core.dart';

import '../../domain/market.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/house_art.dart';
import '../widgets/tone.dart';
import 'home_page.dart';

/// Side-by-side figures; the best value of each row is highlighted.
class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final homes = [for (final id in market.prefs.compare) ?market.home(id)];
    final rows =
        <(String, String Function(Property), num Function(Property)?, bool)>[
          ('Price', (h) => dollars(h.price), (h) => h.price, true),
          (
            'Monthly cost',
            (h) => dollars(market.costOf(h.price, fee: h.monthlyFee).total),
            (h) => market.costOf(h.price, fee: h.monthlyFee).total,
            true,
          ),
          (
            'Unit price',
            (h) => market.perSize(h.pricePerSqft),
            (h) => h.pricePerSqft,
            true,
          ),
          ('Size', (h) => market.size(h.sqft), (h) => h.sqft, false),
          ('Bedrooms', (h) => '${h.beds}', (h) => h.beds, false),
          ('Bathrooms', (h) => '${h.baths}', (h) => h.baths, false),
          ('Built', (h) => '${h.year}', (h) => h.year, false),
          (
            'Building fee',
            (h) => h.monthlyFee == 0 ? 'None' : dollars(h.monthlyFee),
            (h) => h.monthlyFee,
            true,
          ),
          ('Area', (h) => h.area, null, false),
          ('Type', (h) => h.type.label, null, false),
        ];
    return Scaffold(
      appBar: AppBar(title: const Text('Compare')),
      body: homes.isEmpty
          ? const EmptyState(
              icon: Icons.compare_arrows_rounded,
              title: 'Nothing to compare',
              message: 'Tick up to three saved homes.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final h in homes) Expanded(child: _Head(h))],
                ),
                const SizedBox(height: Gap.sm),
                for (final (label, text, value, lowest) in rows) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 4),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final h in homes)
                        Expanded(
                          child: _Value(
                            text(h),
                            best:
                                value != null &&
                                isBest(h, homes, value, lowest: lowest),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: Gap.xl),
                Text(
                  'Amenities',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
                for (final f in features)
                  if (homes.any((h) => h.features.contains(f)))
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.md),
                      child: Column(
                        spacing: 4,
                        children: [
                          Text(
                            f,
                            style: context.text.labelMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          Row(
                            children: [
                              for (final h in homes)
                                Expanded(
                                  child: h.features.contains(f)
                                      ? Icon(
                                          Icons.check_circle_rounded,
                                          size: 20,
                                          color: context.tone(
                                            const Color(0xFF15803D),
                                          ),
                                        )
                                      : Icon(
                                          Icons.remove_rounded,
                                          size: 20,
                                          color: context.colors.outline,
                                        ),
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

class _Head extends StatelessWidget {
  const _Head(this.home);

  final Property home;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      children: [
        InkWell(
          onTap: () => context.push<void>(HomeDetailPage(id: home.id)),
          borderRadius: BorderRadius.circular(14),
          child: Column(
            spacing: 6,
            children: [
              SizedBox(height: 86, child: HouseArt(home, radius: 14)),
              SizedBox(
                height: 38,
                child: Text(
                  home.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.text.titleSmall,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => context.toggleCompare(home.id),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
}

class _Value extends StatelessWidget {
  const _Value(this.text, {required this.best});

  final String text;
  final bool best;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 4),
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: best
          ? const Color(0xFF15803D).withValues(alpha: 0.14)
          : context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(10),
    ),
    child: FittedBox(
      child: Text(
        text,
        style: context.text.titleSmall?.copyWith(
          color: best ? context.tone(const Color(0xFF15803D)) : null,
        ),
      ),
    ),
  );
}
