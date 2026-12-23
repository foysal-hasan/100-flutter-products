import 'package:solemate/core/core.dart';

import '../../domain/fit_profile.dart';
import '../../domain/shoe_size.dart';
import '../cubits/preferences_cubit.dart';

/// Measures the foot and explains the size per fit.
class FitPage extends StatefulWidget {
  const FitPage({super.key});

  @override
  State<FitPage> createState() => _FitPageState();
}

class _FitPageState extends State<FitPage> {
  late FitProfile _profile =
      context.read<CollectionCubit<FitProfile>>().items.firstOrNull ??
      const FitProfile(footLengthCm: 26);

  Future<void> _save() async {
    final profiles = context.read<CollectionCubit<FitProfile>>();
    final isSaved = profiles.items.isEmpty
        ? await profiles.add(_profile)
        : await profiles.update(_profile);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast(
        'Your size is ${context.read<PreferencesCubit>().state.sizes.format(_profile.baseSize)}',
      );
  }

  void _edit({double? length, FootWidth? width}) => setState(
    () => _profile = FitProfile(
      id: _profile.id,
      footLengthCm: length ?? _profile.footLengthCm,
      width: width ?? _profile.width,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your fit')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Container(
          height: 208,
          decoration: BoxDecoration(
            color: context.colors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(28),
          ),
          child: CustomPaint(
            painter: _FootPainter(
              length: _profile.footLengthCm,
              width: _profile.width,
              color: context.colors.primary,
              ink: context.colors.onSurface,
            ),
          ),
        ),
        const SizedBox(height: Gap.xl),
        Text(
          '${_profile.footLengthCm.toStringAsFixed(1)} cm',
          style: context.text.headlineMedium,
        ),
        Text(
          'Stand with your heel to a wall and measure to the longest toe.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Slider(
          value: _profile.footLengthCm,
          min: FitProfile.minLength,
          max: FitProfile.maxLength,
          divisions: ((FitProfile.maxLength - FitProfile.minLength) * 10)
              .round(),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          onChanged: (value) =>
              _edit(length: double.parse(value.toStringAsFixed(1))),
        ),
        const SizedBox(height: Gap.sm),
        Text('Foot width', style: context.text.titleSmall),
        const SizedBox(height: Gap.sm),
        SegmentedButton<FootWidth>(
          showSelectedIcon: false,
          segments: [
            for (final width in FootWidth.values)
              ButtonSegment(value: width, label: Text(width.label)),
          ],
          selected: {_profile.width},
          onSelectionChanged: (widths) => _edit(width: widths.first),
        ),
        const SectionHeader('What to buy'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final fit in [
                ShoeFit.trueToSize,
                ShoeFit.small,
                ShoeFit.large,
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(fit.label, style: context.text.bodyLarge),
                      ),
                      Text(
                        context.sizes.format(_profile.sizeFor(fit)),
                        style: context.text.titleMedium,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save my fit')),
    ),
  );
}

/// Footprint next to a ruler; the length follows the measurement.
class _FootPainter extends CustomPainter {
  const _FootPainter({
    required this.length,
    required this.width,
    required this.color,
    required this.ink,
  });

  final double length;
  final FootWidth width;
  final Color color;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 28.0;
    final perCm = (size.width - left * 2) / FitProfile.maxLength;
    final end = left + length * perCm;
    final middle = size.height * 0.42;
    final spread = switch (width) {
      FootWidth.narrow => 0.84,
      FootWidth.regular => 1.0,
      FootWidth.wide => 1.16,
    };
    double y(double offset) => middle + offset * spread;
    final span = end - left;
    final sole = Path()
      ..moveTo(left, y(0))
      ..cubicTo(
        left,
        y(-40),
        left + span * 0.22,
        y(-34),
        left + span * 0.4,
        y(-26),
      )
      ..cubicTo(
        left + span * 0.62,
        y(-30),
        left + span * 0.78,
        y(-50),
        left + span * 0.86,
        y(-30),
      )
      ..cubicTo(
        left + span * 0.9,
        y(0),
        left + span * 0.82,
        y(36),
        left + span * 0.68,
        y(36),
      )
      ..cubicTo(
        left + span * 0.5,
        y(36),
        left + span * 0.4,
        y(24),
        left + span * 0.26,
        y(30),
      )
      ..cubicTo(left + span * 0.08, y(38), left, y(24), left, y(0))
      ..close();
    final fill = Paint()..color = color.withValues(alpha: 0.85);
    canvas.drawPath(sole, fill);
    final toes = [
      (0.93, -30.0, 11.0),
      (0.945, -9.0, 8.0),
      (0.925, 8.0, 7.0),
      (0.89, 22.0, 6.5),
      (0.84, 34.0, 6.0),
    ];
    for (final (along, offset, radius) in toes) {
      canvas.drawCircle(Offset(left + span * along, y(offset)), radius, fill);
    }
    final base = size.height - 36;
    final line = Paint()
      ..color = ink.withValues(alpha: 0.45)
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(left, base), Offset(size.width - left, base), line);
    for (var cm = 0; cm <= FitProfile.maxLength; cm++) {
      final x = left + cm * perCm;
      canvas.drawLine(
        Offset(x, base),
        Offset(x, base + (cm % 5 == 0 ? 14 : 7)),
        line,
      );
    }
    canvas.drawLine(
      Offset(end, middle - 56),
      Offset(end, base + 16),
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_FootPainter old) =>
      old.length != length || old.width != width || old.color != color;
}
