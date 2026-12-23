import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';

const restColor = Color(0xFF14B8A6);

extension PhaseColor on Phase {
  Color color(BuildContext context) =>
      this == Phase.focus ? context.colors.primary : restColor;
}

extension DistractionIcon on DistractionReason {
  IconData get icon => switch (this) {
    DistractionReason.phone => Icons.smartphone_rounded,
    DistractionReason.people => Icons.people_alt_rounded,
    DistractionReason.thoughts => Icons.psychology_alt_rounded,
    DistractionReason.noise => Icons.volume_up_rounded,
    DistractionReason.other => Icons.more_horiz_rounded,
  };
}

extension FocusContext on BuildContext {
  /// Lightens user-chosen colours so that text in them stays legible on dark.
  Color readable(Color color) => Theme.of(this).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.35)!
      : Color.lerp(color, Colors.black, 0.15)!;

  Color get muted => colors.onSurfaceVariant;

  /// Project of the task with [taskId]. Rebuilds with both collections.
  Project? projectOf(String? taskId) {
    final task = watch<CollectionCubit<FocusTask>>().byId(taskId ?? '');
    return watch<CollectionCubit<Project>>().byId(task?.projectId ?? '');
  }

  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

/// Multi-select chip with readable text in both states.
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tone = selected ? context.colors.onPrimary : context.colors.onSurface;
    return FilterChip(
      avatar: icon == null ? null : Icon(icon, size: 17, color: tone),
      label: Text(label, style: TextStyle(color: tone)),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.value, required this.onChanged});

  static const colors = [
    0xFFF97316,
    0xFFEAB308,
    0xFF22C55E,
    0xFF14B8A6,
    0xFF3B82F6,
    0xFF6366F1,
    0xFFA855F7,
    0xFFEC4899,
    0xFF94A3B8,
  ];

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 10,
    children: [
      for (final color in {...colors, value})
        Semantics(
          button: true,
          selected: color == value,
          label: 'Colour',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onChanged(color),
            child: CircleAvatar(
              radius: 19,
              backgroundColor: Color(color),
              child: color == value
                  ? const Icon(Icons.check_rounded, color: Colors.white)
                  : null,
            ),
          ),
        ),
    ],
  );
}

/// Small heading above a form field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(label, style: context.text.titleSmall),
  );
}
