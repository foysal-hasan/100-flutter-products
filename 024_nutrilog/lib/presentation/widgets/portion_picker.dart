import 'package:nutrilog/core/core.dart';

/// Chooses grams by servings, slider or single steps.
class PortionPicker extends StatelessWidget {
  const PortionPicker({
    super.key,
    required this.grams,
    required this.serving,
    required this.onChanged,
  });

  final int grams;

  /// Grams in one serving; hides the serving chips when zero.
  final int serving;
  final ValueChanged<int> onChanged;

  static const _max = 1000;

  @override
  Widget build(BuildContext context) {
    void set(num value) => onChanged(value.round().clamp(5, _max));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Less',
              onPressed: grams <= 5 ? null : () => set(grams - 5),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Text(
                '$grams g',
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'More',
              onPressed: grams >= _max ? null : () => set(grams + 5),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        Slider(
          value: grams.clamp(5, 600).toDouble(),
          min: 5,
          max: 600,
          onChanged: (v) => set((v / 5).round() * 5),
        ),
        if (serving > 0)
          ChoiceChips<double>(
            values: const [0.5, 1, 1.5, 2],
            selected: grams / serving,
            labelOf: (s) =>
                '${s % 1 == 0 ? s.round() : s} ${s <= 1 ? 'serving' : 'servings'}',
            onSelected: (s) => set(serving * s),
          ),
      ],
    );
  }
}
