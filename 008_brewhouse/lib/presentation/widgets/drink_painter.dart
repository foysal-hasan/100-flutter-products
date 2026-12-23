part of 'drink_art.dart';

const _coffee = 0xFF4A2A1C;
const _tan = 0xFFB88558;
const _foam = 0xFFFFF6E8;

/// Contents of a glass from the bottom up, as shares of the filled height.
typedef _Recipe = ({List<(int, double)> layers, bool iced, bool mug});

/// Draws a drink in a 100 by 100 box.
class _DrinkPainter {
  const _DrinkPainter(this.canvas, this.config);

  final Canvas canvas;
  final DrinkConfig config;

  int get _milk => switch (config.milk) {
    Milk.whole => 0xFFFFFAF0,
    Milk.skimmed => 0xFFF4F3EF,
    Milk.oat => 0xFFF1E3CB,
    Milk.almond => 0xFFF5EADB,
    Milk.none => _coffee,
  };

  bool get _black => config.milk == Milk.none;

  _Recipe _recipe(String art) {
    // Extra shots push the coffee share up.
    final shot = config.extraShots * 0.08;
    return switch (art) {
      'cortado' => (
        layers: [
          (_coffee, 0.3 + shot),
          (_black ? _coffee : _tan, 0.5 - shot),
          (_black ? 0xFFB07A45 : _foam, 0.2),
        ],
        iced: false,
        mug: false,
      ),
      'flat' => (
        layers: [
          (_coffee, 0.18 + shot),
          (_black ? _coffee : _tan, 0.68 - shot),
          (_black ? 0xFFB07A45 : _foam, 0.14),
        ],
        iced: false,
        mug: true,
      ),
      'latte' => (
        layers: [
          (_milk, 0.34 - shot / 2),
          (_black ? _coffee : _tan, 0.24),
          (_coffee, 0.18 + shot / 2),
          (_black ? 0xFFB07A45 : _foam, 0.24),
        ],
        iced: false,
        mug: true,
      ),
      'mocha' => (
        layers: [(0xFF2E1710, 0.3), (0xFF7A4A33, 0.46), (_foam, 0.24)],
        iced: false,
        mug: true,
      ),
      'coldbrew' => (
        layers: [(0xFF2A1610, 0.62), (0xFF4A2A1C, 0.38)],
        iced: true,
        mug: false,
      ),
      'icedlatte' => (
        layers: [
          (_milk, 0.42 - shot),
          (_black ? _coffee : 0xFFCDA071, 0.26),
          (_coffee, 0.32 + shot),
        ],
        iced: true,
        mug: false,
      ),
      'tonic' => (
        layers: [
          (0xFFF3EFD8, 0.52 - shot),
          (0xFFD08A45, 0.16),
          (_coffee, 0.32 + shot),
        ],
        iced: true,
        mug: false,
      ),
      'matcha' => (
        layers: [
          (_black ? 0xFF8DB35A : _milk, 0.34),
          (0xFFA9C774, 0.24),
          (0xFF76983F, 0.28),
          (0xFFDDE8BF, 0.14),
        ],
        iced: false,
        mug: true,
      ),
      'chai' => (
        layers: [
          (0xFFB06A35, 0.3),
          (_black ? 0xFFB06A35 : 0xFFCF9A66, 0.5),
          (_foam, 0.2),
        ],
        iced: false,
        mug: true,
      ),
      'mint' => (
        layers: [(0xFFC9D98A, 0.6), (0xFFDDE8AF, 0.4)],
        iced: false,
        mug: true,
      ),
      _ => (
        layers: [(0xFF331B11, 0.8), (0xFF5A3220, 0.14), (0xFFB07A45, 0.06)],
        iced: false,
        mug: true,
      ),
    };
  }

  void draw(String art) {
    final recipe = _recipe(art);
    final mug = recipe.mug;
    final top = art == 'cortado' ? 38.0 : (mug ? 34.0 : 18.0);
    const bottom = 88.0;
    final wide = mug ? 27.0 : (art == 'cortado' ? 21.0 : 23.0);
    final narrow = mug ? 23.0 : (art == 'cortado' ? 17.0 : 17.5);
    final centre = mug ? 46.0 : 50.0;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(centre + 2, 90), width: 66, height: 9),
      _fill(0x26000000),
    );
    if (mug) {
      canvas.drawArc(
        Rect.fromLTWH(centre + wide - 9, top + 10, 27, 27),
        -math.pi / 2,
        math.pi,
        false,
        _stroke(0xD9FFFFFF, 5.5),
      );
    }

    double half(double y) =>
        narrow + (wide - narrow) * (bottom - y) / (bottom - top);
    final glass = Path()
      ..moveTo(centre - wide, top)
      ..lineTo(centre + wide, top)
      ..lineTo(centre + narrow + 1, bottom - 7)
      ..quadraticBezierTo(centre + narrow, bottom, centre + narrow - 7, bottom)
      ..lineTo(centre - narrow + 7, bottom)
      ..quadraticBezierTo(
        centre - narrow,
        bottom,
        centre - narrow - 1,
        bottom - 7,
      )
      ..close();
    canvas
      ..drawPath(glass, _fill(0x66FFFFFF))
      ..save()
      ..clipPath(glass);
    final fillTop = top + 6;
    final fillHeight = bottom - 3 - fillTop;
    var y = bottom - 3;
    for (final (color, share) in recipe.layers) {
      final height = fillHeight * share;
      canvas.drawRect(
        Rect.fromLTRB(centre - 40, y - height - 0.4, centre + 40, y),
        _fill(color),
      );
      y -= height;
    }
    if (config.syrup != Syrup.none && !_isTea(art)) {
      canvas.drawRect(
        Rect.fromLTRB(centre - 40, bottom - 8, centre + 40, bottom - 3),
        _fill(0xFFC9852F),
      );
    }
    if (recipe.iced) _ice(centre, fillTop);
    canvas
      ..drawRect(
        Rect.fromLTWH(centre - half(top) + 6, top, 5, bottom - top),
        _fill(0x33FFFFFF),
      )
      ..restore()
      ..drawPath(glass, _stroke(0xB3FFFFFF, 2.2));
    _garnish(art, centre, top);
    if (!recipe.iced) _steam(centre, top);
  }

  bool _isTea(String art) => art == 'mint' || art == 'matcha';

  void _ice(double centre, double top) {
    for (final (dx, dy, angle) in const [
      (-10.0, 9.0, 0.3),
      (8.0, 7.0, -0.4),
      (-3.0, 24.0, 0.7),
      (11.0, 26.0, 0.1),
    ]) {
      canvas
        ..save()
        ..translate(centre + dx, top + dy)
        ..rotate(angle)
        ..drawRRect(
          RRect.fromLTRBR(-7, -7, 7, 7, const Radius.circular(3)),
          _fill(0x66FFFFFF),
        )
        ..drawRRect(
          RRect.fromLTRBR(-7, -7, 7, 7, const Radius.circular(3)),
          _stroke(0x99FFFFFF, 1),
        )
        ..restore();
    }
  }

  void _steam(double centre, double top) {
    for (final dx in const [-10.0, 2.0, 14.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(centre + dx, top - 6)
          ..cubicTo(
            centre + dx - 7,
            top - 13,
            centre + dx + 7,
            top - 18,
            centre + dx,
            top - 26,
          ),
        _stroke(0x80FFFFFF, 2.6),
      );
    }
  }

  void _garnish(String art, double centre, double top) {
    switch (art) {
      case 'tonic':
        canvas
          ..drawCircle(Offset(centre + 21, top), 12, _fill(0xFFF08A24))
          ..drawCircle(Offset(centre + 21, top), 9.4, _fill(0xFFFFC26B));
        for (var i = 0; i < 3; i++) {
          final d = Offset.fromDirection(i * math.pi / 3, 9.4);
          canvas.drawLine(
            Offset(centre + 21, top) - d,
            Offset(centre + 21, top) + d,
            _stroke(0xFFF08A24, 1.4),
          );
        }
      case 'mint':
        for (final (dx, dy, angle) in const [
          (-9.0, 10.0, 0.5),
          (4.0, 14.0, -0.5),
          (12.0, 8.0, 0.9),
          (-3.0, 22.0, 2.4),
        ]) {
          canvas
            ..save()
            ..translate(centre + dx, top + dy)
            ..rotate(angle)
            ..drawPath(
              Path()
                ..moveTo(-9, 0)
                ..quadraticBezierTo(0, -7, 9, 0)
                ..quadraticBezierTo(0, 7, -9, 0),
              _fill(0xFF4F9A54),
            )
            ..restore();
        }
      case 'mocha' || 'chai' || 'latte':
        final random = math.Random(art.length);
        for (var i = 0; i < 12; i++) {
          canvas.drawCircle(
            Offset(
              centre - 18 + random.nextDouble() * 36,
              top + 8 + random.nextDouble() * 5,
            ),
            1.1,
            _fill(art == 'mocha' ? 0xFF5B3420 : 0xFFB8733A),
          );
        }
    }
  }
}
