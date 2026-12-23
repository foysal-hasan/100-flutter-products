import 'package:loanlens/core/core.dart';

/// Teal headline panel shared by the planning tools.
class SavingsPanel extends StatelessWidget {
  const SavingsPanel({
    super.key,
    required this.caption,
    required this.amount,
    required this.detail,
    this.child,
  });

  final String caption;
  final String amount;
  final String detail;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: const Color(0xFF0E7490),
      child: CustomPaint(
        painter: const _RipplePainter(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                caption,
                style: context.text.bodyMedium?.copyWith(color: Colors.white),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  child: Text(
                    amount,
                    style: context.text.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Text(
                detail,
                style: context.text.titleSmall?.copyWith(color: Colors.white),
              ),
              ?child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// Concentric lens rings in the corner.
class _RipplePainter extends CustomPainter {
  const _RipplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 20, 10);
    canvas.clipRect(Offset.zero & size);
    for (var i = 3; i > 0; i--) {
      canvas.drawCircle(
        center,
        i * 42.0,
        Paint()..color = Colors.white.withValues(alpha: 0.06),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => false;
}
