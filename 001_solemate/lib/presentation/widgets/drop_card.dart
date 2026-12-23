import 'package:solemate/core/core.dart';

import '../../domain/drop.dart';
import '../../domain/sneaker.dart';
import '../pages/drop_page.dart';
import 'countdown.dart';
import 'shoe_art.dart';

/// Dark poster with a live countdown for the most urgent drop.
class DropHeroCard extends StatefulWidget {
  const DropHeroCard(this.drop, {super.key});

  final Drop drop;

  @override
  State<DropHeroCard> createState() => _DropHeroCardState();
}

class _DropHeroCardState extends State<DropHeroCard> {
  @override
  Widget build(BuildContext context) {
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(
      widget.drop.sneakerId,
    );
    if (shoe == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final isOpen = widget.drop.phaseAt(now) == DropPhase.open;
    final next = widget.drop.nextMoment(now);
    return GestureDetector(
      onTap: () => context.push<void>(DropPage(dropId: widget.drop.id)),
      child: DropPoster(
        shoe: shoe,
        height: 228,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LiveLabel(
              isOpen
                  ? '${widget.drop.kind.label} open'
                  : 'Next ${widget.drop.kind.label.toLowerCase()}',
              isLive: isOpen,
            ),
            const Spacer(),
            Text(
              shoe.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 2),
            if (next != null)
              Countdown(
                key: ValueKey(next),
                until: next,
                onDone: () => setState(() {}),
                builder: (context, left) => Text(
                  '${isOpen ? 'Closes in' : 'Opens in'} ${Countdown.format(left)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LiveLabel extends StatelessWidget {
  const _LiveLabel(this.label, {required this.isLive});

  final String label;
  final bool isLive;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: isLive
          ? context.colors.primary
          : Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: context.text.labelMedium?.copyWith(
        color: isLive ? context.colors.onPrimary : Colors.white,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Coloured backdrop with concentric rings behind a large shoe.
class DropPoster extends StatelessWidget {
  const DropPoster({
    super.key,
    required this.shoe,
    required this.height,
    this.child,
  });

  final Sneaker shoe;
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final color = Color(shoe.colorValue);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: _RingsPainter(color, Color(shoe.accentValue)),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned(
                right: child == null ? 0 : -14,
                left: child == null ? 0 : null,
                top: child == null ? 0 : 6,
                bottom: child == null ? 0 : null,
                width: child == null ? null : 226,
                child: child == null
                    ? Center(
                        child: SizedBox(
                          width: 270,
                          child: ShoeArt(shoe, tilt: -0.24),
                        ),
                      )
                    : ShoeArt(shoe, tilt: -0.3),
              ),
              if (child != null)
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                  ),
                ),
              if (child != null)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color, this.accent);

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color.lerp(color, Colors.black, 0.38)!,
            Color.lerp(color, Colors.black, 0.82)!,
          ],
        ).createShader(rect),
    );
    final center = Offset(size.width * 0.7, size.height * 0.45);
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(
        center,
        i * 42.0,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = accent.withValues(alpha: 0.30 - i * 0.045),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.color != color || old.accent != accent;
}

/// Compact row for lists of drops.
class DropTile extends StatelessWidget {
  const DropTile(this.drop, {super.key, required this.trailing});

  final Drop drop;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(drop.sneakerId);
    if (shoe == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final phase = drop.phaseAt(now);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(DropPage(dropId: drop.id)),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CustomPaint(
                painter: _RingsPainter(
                  Color(shoe.colorValue),
                  Color(shoe.accentValue),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Center(child: ShoeArt(shoe, tilt: -0.24)),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shoe.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${drop.kind.label}, ${drop.pairs} pairs, '
                  '${Fmt.money(shoe.price, decimals: 0)}',
                  maxLines: 2,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  switch (phase) {
                    DropPhase.upcoming =>
                      'Opens ${Fmt.weekday(drop.opensAt)}, ${Fmt.time(drop.opensAt)}',
                    DropPhase.open =>
                      'Closes ${Fmt.weekday(drop.closesAt)}, ${Fmt.time(drop.closesAt)}',
                    DropPhase.closed => 'Closed ${Fmt.dayMonth(drop.closesAt)}',
                  },
                  maxLines: 2,
                  style: context.text.labelMedium?.copyWith(
                    color: phase == DropPhase.open
                        ? context.colors.primary
                        : null,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
