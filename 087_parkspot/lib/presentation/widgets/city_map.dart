import 'dart:math' as math;

import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import 'city_plan.dart';

/// Pannable city plan with a price pin per car park.
class CityMap extends StatefulWidget {
  const CityMap({
    super.key,
    required this.lots,
    required this.parkedAt,
    required this.onSelected,
    this.bottomInset = 0,
  });

  final List<ParkingLot> lots;

  /// Car parks where the driver has a live session.
  final Set<String> parkedAt;
  final ValueChanged<ParkingLot> onSelected;

  /// Height covered by the sheet, so the driver is centred above it.
  final double bottomInset;

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> {
  static const _minimumScale = 0.85;

  /// Pixels per metre, large enough for the plan to fill the view.
  double _scale = _minimumScale;
  final _view = TransformationController();
  Size? _centredFor;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _centre(Size box) {
    _scale = [
      _minimumScale,
      box.width / CityPlanPainter.size.width,
      box.height / CityPlanPainter.size.height,
    ].reduce(math.max);
    final plan = CityPlanPainter.size * _scale;
    final visible = box.height - widget.bottomInset;
    _view.value = Matrix4.translationValues(
      (box.width / 2 - CityPlanPainter.user.dx * _scale).clamp(
        math.min(0, box.width - plan.width),
        0,
      ),
      (visible / 2 - CityPlanPainter.user.dy * _scale).clamp(
        math.min(0, box.height - plan.height),
        0,
      ),
      0,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = constraints.biggest;
      if (_centredFor != box) {
        _centredFor = box;
        _centre(box);
      }
      final plan = CityPlanPainter.size * _scale;
      return InteractiveViewer(
        transformationController: _view,
        constrained: false,
        minScale: 0.8,
        maxScale: 2.2,
        child: SizedBox.fromSize(
          size: plan,
          child: Stack(
            children: [
              CustomPaint(
                size: plan,
                painter: CityPlanPainter(
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),
              ),
              Positioned(
                left: CityPlanPainter.user.dx * _scale - 16,
                top: CityPlanPainter.user.dy * _scale - 16,
                child: const _UserDot(),
              ),
              for (final lot in widget.lots)
                Positioned(
                  left: lot.x * _scale - 40,
                  top: lot.y * _scale - 46,
                  width: 80,
                  child: _Pin(
                    lot: lot,
                    isMine: widget.parkedAt.contains(lot.id),
                    onTap: () => widget.onSelected(lot),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.2),
      shape: BoxShape.circle,
    ),
    child: Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: context.colors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
    ),
  );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.lot, required this.isMine, required this.onTap});

  final ParkingLot lot;
  final bool isMine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final share = lot.freeCount / lot.bayCount;
    final tone = isMine
        ? const Color(0xFF14151A)
        : share > 0.4
        ? freePin
        : share > 0.18
        ? const Color(0xFFB45309)
        : const Color(0xFFB91C1C);
    return Semantics(
      button: true,
      label: '${lot.name}, ${lot.freeCount} bays free',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: tone,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isMine ? context.colors.tertiary : Colors.white,
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: isMine
                  ? Icon(
                      Icons.directions_car_rounded,
                      size: 18,
                      color: context.colors.tertiary,
                    )
                  : Text(
                      '${money(lot.hourlyCents)}/h',
                      maxLines: 1,
                      style: context.text.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            CustomPaint(size: const Size(12, 7), painter: _TipPainter(tone)),
          ],
        ),
      ),
    );
  }

  static const freePin = Color(0xFF15803D);
}

class _TipPainter extends CustomPainter {
  const _TipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TipPainter old) => old.color != color;
}
