import 'package:mathsprint/core/core.dart';

import '../../domain/player.dart';
import 'style.dart';

/// Running track seen from above. The player runs in lane one, the best run
/// so far in lane two.
class TrackView extends StatelessWidget {
  const TrackView({
    super.key,
    required this.player,
    required this.progress,
    this.rivalProgress,
  });

  final Player player;

  /// 0 at the start line, 1 at the finish.
  final double progress;

  /// Null without a run to race against.
  final double? rivalProgress;

  static const _runner = 32.0;

  @override
  Widget build(BuildContext context) {
    final rival = rivalProgress;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: rival == null ? 46 : 88,
        child: CustomPaint(
          painter: TrackPainter(lanes: rival == null ? 1 : 2),
          child: LayoutBuilder(
            builder: (context, box) {
              final reach = box.maxWidth - _runner - 26;
              return Stack(
                children: [
                  _Lane(
                    top: 7,
                    left: 6 + reach * progress.clamp(0.0, 1.0),
                    child: PlayerAvatar(
                      icon: player.icon,
                      color: 0xFF111827,
                      size: _runner,
                    ),
                  ),
                  if (rival != null)
                    _Lane(
                      top: 50,
                      left: 6 + reach * rival.clamp(0.0, 1.0),
                      child: Tooltip(
                        message: 'Your best run',
                        child: Container(
                          width: _runner,
                          height: _runner,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white70,
                          ),
                          child: const Icon(
                            Icons.military_tech_rounded,
                            size: 20,
                            color: Color(0xFF7F1D1D),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Lane extends StatelessWidget {
  const _Lane({required this.top, required this.left, required this.child});

  final double top;
  final double left;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedPositioned(
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOut,
    top: top,
    left: left,
    child: child,
  );
}

/// Red lanes with white lines, a start line and a chequered finish.
class TrackPainter extends CustomPainter {
  const TrackPainter({required this.lanes});

  final int lanes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = trackRed);
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 2;
    final height = size.height / lanes;
    for (var i = 1; i < lanes; i++) {
      canvas.drawLine(
        Offset(0, height * i),
        Offset(size.width, height * i),
        line,
      );
    }
    // Distance marks.
    final mark = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.5;
    for (var i = 1; i < 10; i++) {
      final x = 22 + (size.width - 44) * i / 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), mark);
    }
    // Finish line.
    const cell = 7.0;
    for (var column = 0; column < 2; column++) {
      for (var row = 0; row * cell < size.height; row++) {
        canvas.drawRect(
          Rect.fromLTWH(
            size.width - 18 + column * cell,
            row * cell,
            cell,
            cell,
          ),
          Paint()
            ..color = (row + column).isEven
                ? Colors.white
                : const Color(0xFF1F2937),
        );
      }
    }
  }

  @override
  bool shouldRepaint(TrackPainter old) => old.lanes != lanes;
}
