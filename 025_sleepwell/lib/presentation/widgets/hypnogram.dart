import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';

Color stageColor(SleepStage stage) => switch (stage) {
  SleepStage.awake => const Color(0xFFF2B15F),
  SleepStage.rem => const Color(0xFF5CC8E0),
  SleepStage.light => const Color(0xFF9A8CFF),
  SleepStage.deep => const Color(0xFF5B4BE0),
};

/// Stepped sleep-stage chart with one lane per stage.
class Hypnogram extends StatelessWidget {
  const Hypnogram({super.key, required this.night});

  final Night night;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 160,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final stage in SleepStage.values)
                  Text(stage.label, style: context.text.labelSmall),
              ],
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _HypnogramPainter(
                  night.stages,
                  context.colors.outlineVariant,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: Gap.sm),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(Fmt.time(night.bedtime)),
          Text(Fmt.time(night.wakeTime)),
        ],
      ),
    ],
  );
}

class _HypnogramPainter extends CustomPainter {
  const _HypnogramPainter(this.stages, this.line);

  final List<SleepStage> stages;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final lane = size.height / SleepStage.values.length;
    final slot = size.width / stages.length;
    double y(SleepStage stage) => lane * (stage.index + 0.5);
    for (final stage in SleepStage.values) {
      canvas.drawLine(
        Offset(0, y(stage)),
        Offset(size.width, y(stage)),
        Paint()..color = line,
      );
    }
    for (final (i, stage) in stages.indexed) {
      if (i > 0 && stages[i - 1] != stage) {
        canvas.drawLine(
          Offset(slot * i, y(stages[i - 1])),
          Offset(slot * i, y(stage)),
          Paint()
            ..color = line
            ..strokeWidth = 2,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(slot * (i + 0.5), y(stage)),
            width: slot,
            height: 18,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = stageColor(stage),
      );
    }
  }

  @override
  bool shouldRepaint(_HypnogramPainter old) =>
      old.stages != stages || old.line != line;
}
