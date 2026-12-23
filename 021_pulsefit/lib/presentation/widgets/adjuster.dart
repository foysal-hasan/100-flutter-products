import 'package:pulsefit/core/core.dart';

/// Labelled value with large minus and plus buttons.
class Adjuster extends StatelessWidget {
  const Adjuster({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;

  /// Receives -1 or 1.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: context.text.headlineSmall),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Less $label',
          onPressed: () => onChanged(-1),
          icon: const Icon(Icons.remove_rounded),
        ),
        const SizedBox(width: Gap.sm),
        IconButton.filledTonal(
          tooltip: 'More $label',
          onPressed: () => onChanged(1),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
  );
}
