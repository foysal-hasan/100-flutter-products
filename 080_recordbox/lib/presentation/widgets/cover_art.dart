import 'dart:math' as math;

import 'package:recordbox/core/core.dart';

/// Printed album sleeve. The design depends on the title, the layout of the
/// type on the era.
class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.title,
    required this.artist,
    required this.color,
    required this.year,
  });

  final String title;
  final String artist;
  final int color;
  final int year;

  static const paper = Color(0xFFF6EAD4);

  int get _seed => title.codeUnits.fold(year, (h, c) => (h * 31 + c) % 99991);

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$title by $artist, cover',
    image: true,
    excludeSemantics: true,
    child: AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) {
          final unit = box.maxWidth;
          return ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: CustomPaint(
              painter: _CoverPainter(Color(color), _seed),
              child: unit < 64 ? null : _Type(cover: this, unit: unit),
            ),
          );
        },
      ),
    ),
  );
}

class _Type extends StatelessWidget {
  const _Type({required this.cover, required this.unit});

  final CoverArt cover;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final longest = cover.title
        .split(' ')
        .map((w) => w.length)
        .reduce(math.max);
    final size = math.min(unit * 0.135, unit * 0.86 / (longest * 0.62));
    final title = Text(
      cover.year < 1970 ? cover.title.toUpperCase() : cover.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.text.titleLarge?.copyWith(
        color: CoverArt.paper,
        fontSize: size,
        height: 0.98,
      ),
    );
    final artist = Text(
      cover.artist,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.labelMedium?.copyWith(
        color: CoverArt.paper,
        fontSize: math.max(7, unit * 0.066),
      ),
    );
    final isTopHeavy = cover.year < 1980;
    return Container(
      padding: EdgeInsets.all(unit * 0.07),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: isTopHeavy ? Alignment.topCenter : Alignment.bottomCenter,
          end: isTopHeavy ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0x99000000), Color(0x00000000)],
          stops: const [0.1, 0.55],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isTopHeavy
            ? [title, SizedBox(height: unit * 0.02), artist]
            : [artist, const Spacer(), title],
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.color, this.seed);

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final hsl = HSLColor.fromColor(color);
    Color tone(double lightness, [double shift = 0]) =>
        hsl.withLightness(lightness).withHue((hsl.hue + shift) % 360).toColor();
    final dark = tone(0.17);
    final base = tone(0.32);
    final bright = tone(0.52, 14);
    final warm = tone(0.68, 34);
    const paper = CoverArt.paper;
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * w;
    final random = math.Random(seed);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, fill(dark));
    switch (seed % 8) {
      case 0:
        // Arches.
        for (final (i, c) in [base, bright, warm, paper, dark].indexed) {
          canvas.drawCircle(
            Offset(w * .5, w * 1.02),
            w * (.66 - i * .125),
            fill(c),
          );
        }
      case 1:
        // Setting sun cut by the horizon.
        canvas.drawCircle(Offset(w * .5, w * .62), w * .28, fill(warm));
        for (var i = 0; i < 7; i++) {
          canvas.drawRect(
            Rect.fromLTWH(0, w * (.6 + i * .055), w, w * (.008 + i * .005)),
            fill(dark),
          );
        }
        canvas.drawRect(Rect.fromLTWH(0, w * .88, w, w * .12), fill(bright));
      case 2:
        // Leaning colour bars.
        for (final (i, c) in [base, bright, warm, paper].indexed) {
          canvas.drawPath(
            Path()
              ..moveTo(w * (.28 + i * .19), w)
              ..lineTo(w * (.62 + i * .19), w * .36)
              ..lineTo(w * (.78 + i * .19), w * .36)
              ..lineTo(w * (.44 + i * .19), w)
              ..close(),
            fill(c),
          );
        }
      case 3:
        // Overlapping discs.
        for (final (x, y, c) in [
          (.36, .6, bright),
          (.62, .6, warm),
          (.49, .78, base),
        ]) {
          canvas.drawCircle(
            Offset(w * x, w * y),
            w * .22,
            fill(c.withValues(alpha: .85)),
          );
        }
        canvas.drawCircle(Offset(w * .49, w * .66), w * .045, fill(paper));
      case 4:
        // Night hills.
        canvas.drawCircle(Offset(w * .72, w * .46), w * .1, fill(paper));
        for (final (i, c) in [base, bright, tone(.24)].indexed) {
          final y = .62 + i * .12;
          canvas.drawPath(
            Path()
              ..moveTo(0, w * (y + .05))
              ..cubicTo(
                w * .3,
                w * (y - .16 + i * .06),
                w * .55,
                w * (y + .16),
                w,
                w * (y - .06),
              )
              ..lineTo(w, w)
              ..lineTo(0, w)
              ..close(),
            fill(c),
          );
        }
      case 5:
        // Dot grid growing to one corner.
        for (var y = 0; y < 8; y++) {
          for (var x = 0; x < 8; x++) {
            canvas.drawCircle(
              Offset(w * (.09 + x * .118), w * (.4 + y * .078)),
              w * (.008 + (x + y) * .0027),
              fill((x + y).isEven ? warm : bright),
            );
          }
        }
      case 6:
        // Sound rings around an offset centre.
        for (var i = 9; i > 0; i--) {
          canvas.drawCircle(
            Offset(w * .74, w * .7),
            w * .068 * i,
            line(i.isEven ? bright : warm, .018),
          );
        }
        canvas.drawCircle(Offset(w * .74, w * .7), w * .035, fill(paper));
      default:
        // City of blocks.
        var x = 0.0;
        while (x < 1) {
          final width = .08 + random.nextDouble() * .1;
          final height = .16 + random.nextDouble() * .4;
          canvas.drawRect(
            Rect.fromLTWH(w * x, w * (1 - height), w * width, w * height),
            fill([base, bright, warm][random.nextInt(3)]),
          );
          x += width;
        }
    }
    // Ring wear.
    canvas.drawCircle(
      Offset(w * .5, w * .5),
      w * .47,
      line(Colors.white.withValues(alpha: .05), .012),
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.color != color || old.seed != seed;
}
