import 'package:tuneloft/core/core.dart';

import '../../domain/equalizer.dart';
import '../cubits/preferences_cubit.dart';
import '../music_context.dart';

class EqualizerPage extends StatelessWidget {
  const EqualizerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final eq = prefs.equalizer;
    void save(Equalizer next) =>
        context.read<PreferencesCubit>().save(prefs.copyWith(equalizer: next));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equalizer'),
        actions: [
          Switch(value: eq.isOn, onChanged: (_) => save(eq.toggled())),
          const SizedBox(width: Gap.md),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(eq.preset, style: context.text.titleLarge),
                    ),
                    Text(
                      eq.preamp == 0
                          ? 'No volume change'
                          : 'Volume ${eq.preamp.round()} dB',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: Gap.md),
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _CurvePainter(
                      gains: eq.gains,
                      color: eq.isOn
                          ? context.colors.primary
                          : context.colors.outline,
                      grid: context.colors.outlineVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          SizedBox(
            height: 250,
            child: Row(
              children: [
                for (final (i, band) in Equalizer.bands.indexed)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${eq.gains[i] > 0 ? '+' : ''}${eq.gains[i].round()}',
                          style: context.text.labelLarge,
                        ),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Slider(
                              min: -Equalizer.maxGain,
                              max: Equalizer.maxGain,
                              value: eq.gains[i],
                              semanticFormatterCallback: (v) =>
                                  '$band hertz, ${v.round()} decibels',
                              onChanged: (v) => save(eq.withBand(i, v)),
                            ),
                          ),
                        ),
                        Text(band, style: context.text.labelMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SectionHeader('Presets'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final name in Equalizer.presets.keys)
                ChoiceChip(
                  label: Text(
                    name,
                    style: TextStyle(
                      color: eq.isOn && eq.preset == name
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: eq.isOn && eq.preset == name,
                  onSelected: (_) => save(eq.usePreset(name)),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'Boosting a band lowers the overall volume by the same amount, so '
            'loud passages never distort.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  const _CurvePainter({
    required this.gains,
    required this.color,
    required this.grid,
  });

  final List<double> gains;
  final Color color;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    Offset at(int i) => Offset(
      size.width * (i + .5) / gains.length,
      size.height * (.5 - gains[i] / Equalizer.maxGain * .46),
    );
    final path = Path()
      ..moveTo(0, at(0).dy)
      ..lineTo(at(0).dx, at(0).dy);
    for (var i = 1; i < gains.length; i++) {
      final a = at(i - 1);
      final b = at(i);
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    path.lineTo(size.width, at(gains.length - 1).dy);
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = color.withValues(alpha: .16))
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    for (var i = 0; i < gains.length; i++) {
      canvas.drawCircle(at(i), 5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.gains != gains || old.color != color;
}
