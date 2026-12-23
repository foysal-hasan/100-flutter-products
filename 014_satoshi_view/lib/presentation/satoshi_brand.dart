import 'package:satoshi_view/core/core.dart';

/// Brand with darker orange for text, because bitcoin orange is too light to
/// read on cream.
class SatoshiBrand extends Brand {
  const SatoshiBrand()
    : super(
        color: const Color(0xFFF7931A),
        accent: const Color(0xFF6E56CF),
        font: BrandFont.spaceGrotesk,
        radius: 24,
        lightBackground: const Color(0xFFFBF7F0),
        darkBackground: const Color(0xFF12100E),
      );

  static const _ink = Color(0xFF9A5200);

  @override
  ThemeData theme(Brightness brightness) {
    final base = super.theme(brightness);
    if (brightness == Brightness.dark) return base;
    final bar = base.navigationBarTheme;
    return base.copyWith(
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _ink),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: base.outlinedButtonTheme.style?.copyWith(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? base.colorScheme.onSurface.withValues(alpha: 0.38)
                : _ink,
          ),
        ),
      ),
      navigationBarTheme: bar.copyWith(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final style = bar.labelTextStyle?.resolve(states);
          return states.contains(WidgetState.selected)
              ? style?.copyWith(color: _ink)
              : style;
        }),
      ),
    );
  }
}
