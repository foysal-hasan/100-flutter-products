import 'package:fastwindow/core/core.dart';

import '../widgets/fields.dart';

/// Shown once before the first fast. Pops true when confirmed.
class SafetyPage extends StatefulWidget {
  const SafetyPage({super.key});

  @override
  State<SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<SafetyPage> {
  static const _points = [
    'I am 18 or older.',
    'I am not pregnant or breastfeeding.',
    'I have no history of an eating disorder.',
    'I asked my doctor if I have a condition or take medication.',
  ];

  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    bottomNavigationBar: BottomAction(
      label: 'Continue',
      onPressed: _isConfirmed ? () => context.pop(true) : null,
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      children: [
        Icon(
          Icons.health_and_safety_rounded,
          size: 64,
          color: context.colors.tertiary,
        ),
        const SizedBox(height: 18),
        Text('Before your first fast', style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Fasting does not suit everyone. FastWindow is a timer and a diary. It does not give medical advice.',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        for (final point in _points)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  color: context.colors.tertiary,
                ),
                Expanded(child: Text(point, style: context.text.titleSmall)),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          'End a fast at any time, and always when you feel dizzy, faint or unwell.',
          style: context.text.bodyLarge,
        ),
        const SizedBox(height: 14),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('All of this applies to me'),
          value: _isConfirmed,
          onChanged: (on) => setState(() => _isConfirmed = on ?? false),
        ),
      ],
    ),
  );
}
