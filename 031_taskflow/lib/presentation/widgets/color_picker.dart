import 'package:taskflow/core/core.dart';

/// Swatches shared by projects and labels.
class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.value, required this.onChanged});

  static const colors = [
    0xFF4F46E5,
    0xFF2563EB,
    0xFF0284C7,
    0xFF0D9488,
    0xFF16A34A,
    0xFFD97706,
    0xFFEA580C,
    0xFFBE123C,
    0xFFC026D3,
    0xFF7C3AED,
    0xFF64748B,
  ];

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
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
