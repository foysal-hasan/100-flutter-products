import 'package:calcify/core/core.dart';

enum Palette {
  ember('Ember', Color(0xFFF97316)),
  lagoon('Lagoon', Color(0xFF0D9488)),
  violet('Violet', Color(0xFF7C3AED)),
  rose('Rose', Color(0xFFE11D48)),
  cobalt('Cobalt', Color(0xFF2563EB)),
  moss('Moss', Color(0xFF4D7C0F));

  const Palette(this.label, this.color);

  final String label;
  final Color color;
}

class PaletteCubit extends Cubit<Palette> {
  PaletteCubit(this._services)
    : super(
        Palette.values.asNameMap()[_services.preferences.getString(
              '${_services.namespace}.palette',
            )] ??
            Palette.ember,
      );

  final AppServices _services;

  void select(Palette palette) {
    _services.preferences.setString(
      '${_services.namespace}.palette',
      palette.name,
    );
    emit(palette);
  }
}
