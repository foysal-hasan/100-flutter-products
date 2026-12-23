import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/review.dart';
import '../pages/chat_page.dart';
import '../pages/filter_sheet.dart';
import '../pages/host_page.dart';
import '../pages/photos_page.dart';
import '../stay_context.dart';
import 'room_art.dart';

class ListingFacts extends StatelessWidget {
  const ListingFacts({super.key, required this.home, required this.rating});

  final Listing home;
  final RatingSummary rating;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        for (final (value, label) in [
          (rating.label, 'Rating'),
          ('${home.guests}', 'Guests'),
          ('${home.bedrooms}', home.bedrooms == 1 ? 'Bedroom' : 'Bedrooms'),
          ('${home.beds}', home.beds == 1 ? 'Bed' : 'Beds'),
          ('${home.baths}', home.baths == 1 ? 'Bath' : 'Baths'),
        ])
          Expanded(
            child: Column(
              children: [
                Text(value, style: context.text.titleLarge),
                Text(
                  label,
                  maxLines: 1,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class PhotoStrip extends StatelessWidget {
  const PhotoStrip(this.home, {super.key});

  final Listing home;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 96,
    child: ListView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      children: [
        for (final room in Room.of(home))
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Semantics(
              button: true,
              label: 'Photos, ${room.label}',
              child: GestureDetector(
                onTap: () => context.push<void>(PhotosPage(listing: home)),
                child: SizedBox(
                  width: 130,
                  child: RoomArt(
                    room: room,
                    color: Color(home.color),
                    radius: 14,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class HostRow extends StatelessWidget {
  const HostRow(this.home, {super.key});

  final Listing home;

  Future<void> _message(BuildContext context) async {
    final chat = await context.conversationFor(home);
    if (context.mounted) {
      await context.push<void>(ChatPage(conversationId: chat.id));
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: () => context.push<void>(HostPage(name: home.host)),
    child: Row(
      children: [
        Avatar(home.host, size: 48),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hosted by ${home.host}', style: context.text.titleSmall),
              Text(
                'See profile and other homes',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Message ${home.host}',
          onPressed: () => _message(context),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
        ),
      ],
    ),
  );
}

class AmenityGrid extends StatelessWidget {
  const AmenityGrid(this.amenities, {super.key});

  final List<String> amenities;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      runSpacing: 14,
      children: [
        for (final a in amenities)
          SizedBox(
            width: constraints.maxWidth / 2,
            child: Row(
              children: [
                Icon(
                  amenityIcons[a] ?? Icons.check_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 12),
                Text(a, style: context.text.bodyLarge),
              ],
            ),
          ),
      ],
    ),
  );
}

class HouseRule extends StatelessWidget {
  const HouseRule(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: context.text.bodyLarge)),
      ],
    ),
  );
}
