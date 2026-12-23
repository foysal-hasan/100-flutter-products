import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../widgets/home_art.dart';
import '../widgets/room_art.dart';

class PhotosPage extends StatelessWidget {
  const PhotosPage({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Take the tour')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        SizedBox(height: 220, child: HomeArt(listing, radius: 18)),
        const _Caption('Outside'),
        for (final room in Room.of(listing)) ...[
          SizedBox(
            height: 220,
            child: RoomArt(room: room, color: Color(listing.color), radius: 18),
          ),
          _Caption(room.label),
        ],
      ],
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 22),
    child: Text(text, style: context.text.titleMedium),
  );
}
