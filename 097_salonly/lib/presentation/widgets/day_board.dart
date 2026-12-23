import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/visit.dart';
import '../pages/visit_page.dart';
import '../salon.dart';
import 'tone.dart';

const _firstHour = 9;
const _lastHour = 19;
const _hourHeight = 76.0;
const _columnWidth = 132.0;

double _offset(DateTime t) =>
    (t.hour - _firstHour + t.minute / 60).clamp(0, _lastHour - _firstHour) *
    _hourHeight;

/// Hour grid with a column for each artist on shift.
class DayBoard extends StatelessWidget {
  const DayBoard({super.key, required this.day, required this.visits});

  final DateTime day;
  final List<Visit> visits;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final artists = salon.artists.where((a) => a.worksOn(day)).toList();
    const height = (_lastHour - _firstHour) * _hourHeight;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                const SizedBox(height: 58),
                for (var h = _firstHour; h < _lastHour; h++)
                  SizedBox(
                    height: _hourHeight,
                    child: Text(
                      '$h:00',
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final a in artists)
                    SizedBox(
                      width: _columnWidth,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 64,
                            child: Column(
                              children: [
                                Avatar(a.name, size: 34),
                                Text(
                                  a.name.split(' ').first,
                                  style: context.text.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          _Column(
                            artist: a,
                            day: day,
                            height: height,
                            visits: visits
                                .where((v) => v.artistId == a.id)
                                .toList(),
                            blocks: salon.blocks
                                .where(
                                  (b) =>
                                      b.artistId == a.id &&
                                      b.start.isSameDay(day),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.artist,
    required this.day,
    required this.height,
    required this.visits,
    required this.blocks,
  });

  final Artist artist;
  final DateTime day;
  final double height;
  final List<Visit> visits;
  final List<TimeBlock> blocks;

  @override
  Widget build(BuildContext context) {
    DateTime at(int hour) => DateTime(day.year, day.month, day.day, hour);
    final now = DateTime.now();
    return Container(
      height: height,
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: Stack(
        children: [
          for (var i = 0; i < _lastHour - _firstHour; i++)
            Positioned(
              top: i * _hourHeight,
              left: 0,
              right: 0,
              child: const Divider(),
            ),
          _Shade(from: _offset(at(_firstHour)), to: _offset(at(artist.opens))),
          _Shade(from: _offset(at(artist.closes)), to: height),
          _Shade(
            from: _offset(at(artist.lunch)),
            to: _offset(at(artist.lunch + 1)),
            label: 'Lunch',
          ),
          for (final b in blocks)
            _Shade(
              from: _offset(b.start),
              to: _offset(b.end),
              label: b.reason,
              onTap: () => context.removeWithUndo<TimeBlock>(
                b,
                '${b.reason} removed from ${artist.name}',
              ),
            ),
          for (final v in visits) _VisitBlock(v),
          if (day.isSameDay(now) &&
              now.hour >= _firstHour &&
              now.hour < _lastHour)
            Positioned(
              top: _offset(now),
              left: 0,
              right: 0,
              child: Container(height: 2, color: context.colors.error),
            ),
        ],
      ),
    );
  }
}

class _Shade extends StatelessWidget {
  const _Shade({required this.from, required this.to, this.label, this.onTap});

  final double from;
  final double to;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Positioned(
    top: from,
    left: 0,
    right: 0,
    height: to - from,
    child: Material(
      color: context.colors.onSurface.withValues(alpha: 0.05),
      child: InkWell(
        onTap: onTap,
        child: label == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  onTap == null ? label! : '$label\nTap to remove',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    ),
  );
}

class _VisitBlock extends StatelessWidget {
  const _VisitBlock(this.visit);

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final tone = context.tone(visit.status.color);
    final top = _offset(visit.start);
    final height = _offset(visit.end) - top - 3;
    return Positioned(
      top: top + 1,
      left: 4,
      right: 4,
      height: height,
      child: Material(
        color: Color.alphaBlend(
          tone.withValues(alpha: 0.16),
          context.colors.surfaceContainerLow,
        ),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push<void>(VisitPage(id: visit.id)),
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 2),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: tone, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Salon.watch(context).clientName(visit.clientId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium,
                ),
                if (height > 44)
                  Expanded(
                    child: Text(
                      '${visit.title}\n${Fmt.time(visit.start)}'
                      '${height > 60 ? ' · ${visit.status.label}' : ''}',
                      overflow: TextOverflow.fade,
                      style: context.text.labelSmall?.copyWith(color: tone),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
