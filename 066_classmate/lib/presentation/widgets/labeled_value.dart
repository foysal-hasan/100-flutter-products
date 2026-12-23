import 'package:classmate/core/core.dart';

/// Equal-width row of figures inside one card.
class FigureRow extends StatelessWidget {
  const FigureRow(this.figures, {super.key, this.onDark = false});

  final List<(String value, String label)> figures;

  /// White text for coloured surfaces.
  final bool onDark;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (value, label) in figures)
        Expanded(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: context.text.titleLarge?.copyWith(
                    color: onDark ? Colors.white : null,
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: onDark
                      ? Colors.white.withValues(alpha: 0.85)
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Small caption above a group of form controls.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(label, style: context.text.titleSmall),
  );
}

/// Text field sized and styled like an input that opens a picker.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, suffixIcon: Icon(icon)),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}
