import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';
import '../../domain/home_access.dart';
import '../cubits/preferences_cubit.dart';

/// Door, stairs and floor of the home, with what that means for the range.
class AccessPage extends StatefulWidget {
  const AccessPage({super.key});

  @override
  State<AccessPage> createState() => _AccessPageState();
}

class _AccessPageState extends State<AccessPage> {
  late HomeAccess _access =
      context.read<CollectionCubit<HomeAccess>>().items.firstOrNull ??
      const HomeAccess(doorCm: 80, stairsCm: 100, floor: 0, hasLift: false);

  void _edit({int? door, int? stairs, int? floor, bool? lift}) => setState(
    () => _access = HomeAccess(
      id: _access.id,
      doorCm: door ?? _access.doorCm,
      stairsCm: stairs ?? _access.stairsCm,
      floor: floor ?? _access.floor,
      hasLift: lift ?? _access.hasLift,
    ),
  );

  Future<void> _save() async {
    final all = context.read<CollectionCubit<HomeAccess>>();
    final isSaved = all.items.isEmpty
        ? await all.add(_access)
        : await all.update(_access);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('Saved, every piece is checked against it');
  }

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    final blocked = context
        .watch<CollectionCubit<Furniture>>()
        .items
        .where((p) => _access.check(p.parcels).verdict == FitVerdict.blocked)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('The way in')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SizedBox(
            height: 190,
            child: CustomPaint(
              painter: _EntrancePainter(
                access: _access,
                line: context.colors.onSurface,
                fill: context.colors.primary,
                floor: context.colors.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
          for (final (label, value, min, max, onChanged) in [
            (
              'Narrowest door',
              _access.doorCm,
              55,
              120,
              (int v) => _edit(door: v),
            ),
            (
              'Stairwell width',
              _access.stairsCm,
              60,
              150,
              (int v) => _edit(stairs: v),
            ),
          ]) ...[
            Row(
              children: [
                Expanded(child: Text(label, style: context.text.bodyLarge)),
                Text(units.length(value), style: context.text.titleMedium),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              onChanged: (v) => onChanged(v.round()),
            ),
          ],
          Row(
            children: [
              Expanded(child: Text('Floor', style: context.text.bodyLarge)),
              QuantityStepper(
                value: _access.floor,
                min: 0,
                max: 20,
                onChanged: (v) => _edit(floor: v),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('There is a lift'),
            value: _access.hasLift,
            onChanged: (value) => _edit(lift: value),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Text(
              blocked.isEmpty
                  ? 'Every piece we make reaches your home.'
                  : 'These will not make it: '
                        '${blocked.map((p) => p.name).join(', ')}.',
              style: context.text.bodyLarge,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save')),
      ),
    );
  }
}

/// Door and stairs drawn at the measured proportions.
class _EntrancePainter extends CustomPainter {
  const _EntrancePainter({
    required this.access,
    required this.line,
    required this.fill,
    required this.floor,
  });

  final HomeAccess access;
  final Color line;
  final Color fill;
  final Color floor;

  @override
  void paint(Canvas canvas, Size size) {
    final perCm = (size.height - 24) / 215;
    final ground = size.height - 6;
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(
      Rect.fromLTRB(0, ground, size.width, ground + 4),
      Paint()..color = floor,
    );
    final doorWidth = access.doorCm * perCm;
    final door = Rect.fromLTWH(
      size.width * 0.12,
      ground - HomeAccess.doorHeight * perCm,
      doorWidth,
      HomeAccess.doorHeight * perCm,
    );
    canvas
      ..drawRect(door, Paint()..color = fill.withValues(alpha: 0.18))
      ..drawRect(door, stroke)
      ..drawCircle(
        Offset(door.right - 10, door.center.dy),
        4,
        Paint()..color = fill,
      );
    final stairWidth = access.stairsCm * perCm;
    final left = size.width * 0.52;
    if (access.hasLift) {
      final cabin = Rect.fromLTRB(
        left,
        ground - 180 * perCm,
        left + 110 * perCm,
        ground,
      );
      canvas
        ..drawRect(cabin, Paint()..color = fill.withValues(alpha: 0.18))
        ..drawRect(cabin, stroke)
        ..drawLine(cabin.topCenter, cabin.bottomCenter, stroke);
      return;
    }
    const steps = 7;
    final rise = 150 * perCm / steps;
    for (var i = 0; i < steps; i++) {
      final inset = i * stairWidth * 0.035;
      final step = Rect.fromLTRB(
        left + inset,
        ground - (i + 1) * rise,
        left + stairWidth - inset,
        ground - i * rise,
      );
      canvas
        ..drawRect(
          step,
          Paint()
            ..color = Color.lerp(
              fill.withValues(alpha: 0.42),
              fill.withValues(alpha: 0.12),
              i / steps,
            )!,
        )
        ..drawLine(step.topLeft, step.topRight, stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_EntrancePainter old) =>
      old.access != access || old.line != line;
}
