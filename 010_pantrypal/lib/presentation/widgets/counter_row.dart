import 'package:pantrypal/core/core.dart';

/// Label with a stepper.
class CounterRow extends StatelessWidget {
  const CounterRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  final String title;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: context.text.titleSmall)),
      QuantityStepper(value: value, min: min, onChanged: onChanged),
    ],
  );
}
