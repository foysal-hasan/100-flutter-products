import 'package:keysafe/core/core.dart';

/// Password on a dark card with digits and symbols coloured, which makes it
/// easier to read out or type.
class GeneratedText extends StatelessWidget {
  const GeneratedText(this.value, {super.key});

  final String value;

  static Color _color(String character) {
    if (RegExp(r'\d').hasMatch(character)) return const Color(0xFF6EE7B7);
    if (RegExp('[A-Za-z ]').hasMatch(character)) return Colors.white;
    return const Color(0xFFFCD34D);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: value,
    excludeSemantics: true,
    child: Text.rich(
      TextSpan(
        children: [
          for (final character in value.split(''))
            TextSpan(
              text: character,
              style: TextStyle(color: _color(character)),
            ),
        ],
      ),
      key: const ValueKey('generated'),
      textAlign: TextAlign.center,
      style: context.text.headlineSmall?.copyWith(
        letterSpacing: 0.5,
        height: 1.35,
      ),
    ),
  );
}
