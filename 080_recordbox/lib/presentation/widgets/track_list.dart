import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';

/// Tracks grouped by side with running times. [side] limits it to one side and
/// [current] marks the song under the needle.
class TrackList extends StatelessWidget {
  const TrackList({
    super.key,
    required this.record,
    this.side,
    this.current,
    this.onTap,
  });

  final VinylRecord record;
  final String? side;
  final Track? current;
  final ValueChanged<Track>? onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final s in side == null ? record.sides : [side!]) ...[
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Text(
            'Side $s, ${Fmt.clock(Duration(seconds: record.secondsOn(s)))}',
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        for (final (i, track) in record.tracksOn(s).indexed)
          InkWell(
            onTap: onTap == null ? null : () => onTap!(track),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: track == current
                        ? Icon(
                            Icons.graphic_eq_rounded,
                            size: 20,
                            color: context.colors.primary,
                          )
                        : Text('$s${i + 1}', style: context.text.labelLarge),
                  ),
                  Expanded(
                    child: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyLarge?.copyWith(
                        color: track == current ? context.colors.primary : null,
                        fontWeight: track == current ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  Text(
                    Fmt.clock(Duration(seconds: track.seconds)),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    ],
  );
}
