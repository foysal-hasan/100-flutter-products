import 'package:solemate/core/core.dart';

import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';

/// Size picker. Sold-out sizes stay tappable through [onSoldOut].
class SizeGrid extends StatelessWidget {
  const SizeGrid({
    super.key,
    required this.available,
    required this.selected,
    required this.onSelected,
    this.onSoldOut,
    this.recommended,
    this.watched = const {},
  });

  final List<int> available;
  final int? selected;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onSoldOut;
  final int? recommended;

  /// Sizes with an active restock alert.
  final Set<int> watched;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final size in Sneaker.allSizes)
        _SizeCell(
          label: context.sizes.number(size),
          isAvailable: available.contains(size),
          isSelected: size == selected,
          isRecommended: size == recommended,
          isWatched: watched.contains(size),
          onTap: available.contains(size)
              ? () => onSelected(size)
              : onSoldOut == null
              ? null
              : () => onSoldOut!(size),
        ),
    ],
  );
}

class _SizeCell extends StatelessWidget {
  const _SizeCell({
    required this.label,
    required this.isAvailable,
    required this.isSelected,
    required this.isRecommended,
    required this.isWatched,
    required this.onTap,
  });

  final String label;
  final bool isAvailable;
  final bool isSelected;
  final bool isRecommended;
  final bool isWatched;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? context.colors.surface
        : isAvailable
        ? context.colors.onSurface
        : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isSelected,
      label: isAvailable ? null : 'Sold out, tap to set an alert',
      child: Material(
        color: isSelected
            ? context.colors.onSurface
            : isAvailable
            ? context.colors.surfaceContainerLow
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            width: isRecommended && !isSelected ? 2 : 1,
            color: isRecommended
                ? context.colors.primary
                : context.colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 58,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  label,
                  style: context.text.titleSmall?.copyWith(
                    color: foreground,
                    decoration: isAvailable ? null : TextDecoration.lineThrough,
                  ),
                ),
                if (!isAvailable)
                  Positioned(
                    right: 5,
                    top: 5,
                    child: Icon(
                      isWatched
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      size: 13,
                      color: isWatched ? context.colors.primary : foreground,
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
