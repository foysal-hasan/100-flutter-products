import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../market_scope.dart';
import '../pages/home_page.dart';
import 'house_art.dart';
import 'tone.dart';

class HomeCard extends StatelessWidget {
  const HomeCard(this.home, {super.key});

  final Property home;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final affordable = home.price <= market.budget;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(HomeDetailPage(id: home.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 176,
            child: Stack(
              fit: StackFit.expand,
              children: [
                HouseArt(home),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Row(
                    spacing: 6,
                    children: [
                      if (!home.isActive)
                        _Tag(home.status.label, home.status.color)
                      else if (home.daysListed(DateTime.now()) < 7)
                        const _Tag('New', Color(0xFF1E40AF)),
                      if (home.lastDrop > 0)
                        _Tag(
                          '-${shortPrice(home.lastDrop)}',
                          const Color(0xFF15803D),
                        ),
                    ],
                  ),
                ),
                Positioned(top: 4, right: 4, child: SaveButton(home)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dollars(home.price),
                        style: context.text.headlineSmall,
                      ),
                    ),
                    Text(
                      affordable
                          ? 'In budget'
                          : '${dollars(market.costOf(home.price, fee: home.monthlyFee).total)}/mo',
                      style: context.text.labelMedium?.copyWith(
                        color: affordable
                            ? context.tone(const Color(0xFF15803D))
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${home.title}, ${home.area}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                HomeFacts(home),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Beds, baths and size on one line.
class HomeFacts extends StatelessWidget {
  const HomeFacts(this.home, {super.key});

  final Property home;

  @override
  Widget build(BuildContext context) => Text(
    '${home.beds} bed  ·  ${home.baths} bath  ·  '
    '${Market.watch(context).size(home.sqft)}',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: context.text.labelMedium?.copyWith(color: Colors.white),
    ),
  );
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.home, {super.key});

  final Property home;

  @override
  Widget build(BuildContext context) {
    final saved = Market.watch(context).savedHome(home.id) != null;
    return IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: saved
            ? const Color(0xFFDC2626)
            : const Color(0xFF1F2937),
      ),
      tooltip: saved ? 'Remove from saved' : 'Save home',
      onPressed: () => context.toggleSaved(home),
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
      ),
    );
  }
}

/// Compact row with a thumbnail, used in lists and pickers.
class HomeRow extends StatelessWidget {
  const HomeRow(
    this.home, {
    super.key,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Property home;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap ?? () => context.push<void>(HomeDetailPage(id: home.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(width: 92, height: 68, child: HouseArt(home, radius: 12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(dollars(home.price), style: context.text.titleMedium),
                Text(
                  home.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                if (subtitle == null)
                  HomeFacts(home)
                else
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
