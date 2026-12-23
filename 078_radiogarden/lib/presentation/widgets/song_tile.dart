import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';

/// Track with a save button.
class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.track,
    required this.station,
    required this.isSaved,
    required this.detail,
  });

  final Track track;
  final Station station;
  final bool isSaved;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
              Text(
                '${track.artist}, $detail',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: isSaved ? 'Remove from songs' : 'Save song',
          onPressed: () => context.toggleSong(track, station),
          icon: Icon(
            isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isSaved ? context.colors.tertiary : null,
          ),
        ),
      ],
    ),
  );
}
