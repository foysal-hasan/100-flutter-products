import 'package:pulsefit/core/core.dart';

const effortLabels = ['Easy', 'Steady', 'Solid', 'Hard', 'All out'];

/// Five-step perceived effort scale.
class EffortPicker extends StatelessWidget {
  const EffortPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final (i, label) in effortLabels.indexed)
        Expanded(
          child: Semantics(
            button: true,
            selected: value == i + 1,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(i + 1),
              child: Ink(
                height: 58,
                decoration: BoxDecoration(
                  color: value == i + 1
                      ? context.colors.primary
                      : context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.colors.outlineVariant),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${i + 1}',
                      style: context.text.titleMedium?.copyWith(
                        color: value == i + 1 ? context.colors.onPrimary : null,
                      ),
                    ),
                    FittedBox(
                      child: Text(
                        label,
                        style: context.text.labelSmall?.copyWith(
                          color: value == i + 1
                              ? context.colors.onPrimary
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
