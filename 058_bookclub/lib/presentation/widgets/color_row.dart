import 'package:bookclub/core/core.dart';

/// Binding colours for books and clubs.
const clothColors = [
  Color(0xFF7C2D12), Color(0xFF166534), Color(0xFF1E3A5F), //
  Color(0xFF4C1D95), Color(0xFF9D174D), Color(0xFF44403C), Color(0xFF155E75),
];

class ColorRow extends StatelessWidget {
  const ColorRow({super.key, required this.selected, required this.onSelected});

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 10,
    children: [
      for (final (i, color) in clothColors.indexed)
        Semantics(
          button: true,
          selected: color == selected,
          label: 'Colour ${i + 1}',
          child: GestureDetector(
            onTap: () => onSelected(color),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: color == selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            ),
          ),
        ),
    ],
  );
}
