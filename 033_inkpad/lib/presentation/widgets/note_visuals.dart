import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';

extension NoteColorTone on NoteColor {
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';

  Color tone(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return switch (this) {
      NoteColor.paper => context.colors.surfaceContainerLowest,
      NoteColor.butter => Color(light ? 0xFFFEF0B8 : 0xFF4A3F12),
      NoteColor.peach => Color(light ? 0xFFFFDDC2 : 0xFF50331D),
      NoteColor.rose => Color(light ? 0xFFFBD5DC : 0xFF502A34),
      NoteColor.lilac => Color(light ? 0xFFE5DAFB : 0xFF3A2F54),
      NoteColor.sky => Color(light ? 0xFFD0E7FB : 0xFF1F3A50),
      NoteColor.mint => Color(light ? 0xFFCFEFDC : 0xFF1F4231),
    };
  }
}

/// Row of note colours. Several can be selected at once.
class ColorDots extends StatelessWidget {
  const ColorDots({super.key, required this.selected, required this.onTap});

  final Set<NoteColor> selected;
  final ValueChanged<NoteColor> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final color in NoteColor.values)
        Tooltip(
          message: color.label,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onTap(color),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.tone(context),
                shape: BoxShape.circle,
                border: Border.all(
                  width: selected.contains(color) ? 2.5 : 1,
                  color: selected.contains(color)
                      ? context.colors.primary
                      : context.colors.outline,
                ),
              ),
              child: selected.contains(color)
                  ? Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: context.colors.onSurface,
                    )
                  : null,
            ),
          ),
        ),
    ],
  );
}

/// Swatches for notebooks.
class SwatchPicker extends StatelessWidget {
  const SwatchPicker({super.key, required this.value, required this.onChanged});

  static const colors = [
    0xFFCA8A04,
    0xFFEA580C,
    0xFFDB2777,
    0xFF7C3AED,
    0xFF2563EB,
    0xFF0D9488,
    0xFF16A34A,
    0xFF57534E,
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

/// Multi-select chip with readable text in both states.
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}
