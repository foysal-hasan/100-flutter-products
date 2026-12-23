import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../pages/exhibition_page.dart';
import 'painting.dart';

String showDates(Exhibition show, DateTime now) => switch (show.status(now)) {
  ShowStatus.upcoming => 'Opens ${Fmt.dayMonth(show.opens)}',
  ShowStatus.closingSoon => 'Closes in ${show.daysLeft(now)} days',
  ShowStatus.open => 'Until ${Fmt.date(show.closes)}',
  ShowStatus.closed => 'Closed',
};

/// Poster of an exhibition built around its first work.
class ShowCover extends StatelessWidget {
  const ShowCover(
    this.show, {
    super.key,
    this.tappable = true,
    this.topInset = 0,
  });

  final Exhibition show;
  final bool tappable;

  /// Extra space above the labels, for overlaid app bars.
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final work = context
        .watch<CollectionCubit<Artwork>>()
        .items
        .where((a) => a.exhibitionId == show.id)
        .firstOrNull;
    final now = DateTime.now();
    final soon = show.status(now) == ShowStatus.closingSoon;
    return GestureDetector(
      onTap: tappable
          ? () => context.push<void>(ExhibitionPage(showId: show.id))
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (work == null)
            const CustomPaint(
              painter: PaintingPainter(
                style: ArtStyle.seascape,
                color: Color(0xFF475569),
                seed: 8,
              ),
            )
          else
            Painting(work),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.25, 1],
                colors: [Color(0x1A000000), Color(0xE6120C08)],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20 + topInset, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Label(
                      showDates(show, now),
                      color: soon ? const Color(0xFFB91C1C) : null,
                    ),
                    if (show.ticketed) const _Label('Extra ticket'),
                  ],
                ),
                const Spacer(),
                Text(
                  show.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineLarge?.copyWith(
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  show.intro,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    color: color ?? const Color(0xCC120C08),
    child: Text(
      text,
      style: context.text.labelMedium?.copyWith(color: Colors.white),
    ),
  );
}
