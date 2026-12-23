import 'package:campnest/core/core.dart';

import '../../domain/site.dart';

/// Tappable site plan: waterfront and tents, vans along the track, cabins.
class PlotMap extends StatelessWidget {
  const PlotMap({
    super.key,
    required this.taken,
    required this.selected,
    required this.onSelected,
    this.vansAllowed = true,
  });

  final Set<int> taken;
  final Plot? selected;
  final ValueChanged<Plot>? onSelected;
  final bool vansAllowed;

  Widget _row(List<Plot> plots) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    child: Row(
      spacing: 8,
      children: [
        for (final plot in plots)
          Expanded(
            child: _PlotTile(
              plot: plot,
              taken:
                  taken.contains(plot.number) ||
                  (plot.type == PlotType.van && !vansAllowed),
              selected: plot == selected,
              onTap: onSelected == null ? null : () => onSelected!(plot),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final all = Plot.all;
    final label = context.text.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: dark ? const Color(0xFF252B1A) : const Color(0xFFDDE5C6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipPath(
              clipper: _ShoreClipper(),
              child: Container(
                height: 46,
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 8),
                alignment: Alignment.center,
                color: dark ? const Color(0xFF1F4A5A) : const Color(0xFF7FB6C4),
                child: Text(
                  'Waterfront',
                  style: label?.copyWith(
                    color: dark ? Colors.white : const Color(0xFF12323B),
                  ),
                ),
              ),
            ),
            _row(all.sublist(0, 4)),
            _row(all.sublist(4, 8)),
            Container(
              height: 26,
              margin: const EdgeInsets.symmetric(vertical: 5),
              color: dark ? const Color(0xFF4A4030) : const Color(0xFFCDB98F),
              alignment: Alignment.center,
              child: Text('Access track', style: label),
            ),
            _row(all.sublist(8, 12)),
            _row(all.sublist(12, 16)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ShoreClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 8);
    const waves = 6;
    for (var i = 0; i < waves; i++) {
      final step = size.width / waves;
      path.quadraticBezierTo(
        step * (i + 0.5),
        size.height - (i.isEven ? 0 : 16),
        step * (i + 1),
        size.height - 8,
      );
    }
    return path
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_ShoreClipper old) => false;
}

class _PlotTile extends StatelessWidget {
  const _PlotTile({
    required this.plot,
    required this.taken,
    required this.selected,
    required this.onTap,
  });

  final Plot plot;
  final bool taken;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected
        ? colors.onPrimary
        : colors.onSurface.withValues(alpha: taken ? 0.35 : 1);
    return Semantics(
      label:
          '${plot.type.label} ${plot.number}'
          '${taken ? ', not available' : ''}',
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? colors.primary
            : taken
            ? colors.surfaceContainerLow.withValues(alpha: 0.35)
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: ValueKey('plot_${plot.number}'),
          borderRadius: BorderRadius.circular(12),
          onTap: taken ? null : onTap,
          child: SizedBox(
            height: 54,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  taken ? Icons.block_rounded : plot.type.icon,
                  size: 20,
                  color: ink,
                ),
                Text(
                  '${plot.number}',
                  style: context.text.labelMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
