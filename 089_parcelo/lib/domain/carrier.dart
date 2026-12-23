/// A delivery company and the shape of its tracking codes.
enum Carrier {
  swiftline(
    'Swiftline',
    0xFF1D5FBF,
    phone: '0800 555 0110',
    hours: 'Every day, 7:00 to 21:00',
  ),
  kestrel(
    'Kestrel Post',
    0xFFB4232C,
    phone: '0800 555 0142',
    hours: 'Mon to Sat, 8:00 to 18:00',
  ),
  roadrunner(
    'Roadrunner',
    0xFF6D45B8,
    phone: '0800 555 0187',
    hours: 'Mon to Fri, 8:00 to 20:00',
  ),
  other('Other carrier', 0xFF5F6B7A, phone: '', hours: '');

  const Carrier(
    this.label,
    this.colorValue, {
    required this.phone,
    required this.hours,
  });

  final String label;
  final int colorValue;
  final String phone;
  final String hours;

  /// Whether [code] has this carrier's format and a correct check digit.
  bool accepts(String code) => switch (this) {
    swiftline =>
      RegExp(r'^SW\d{9}$').hasMatch(code) &&
          _swiftlineCheck(code.substring(2, 10)) == code[10],
    kestrel =>
      RegExp(r'^KP\d{9}KE$').hasMatch(code) &&
          _kestrelCheck(code.substring(2, 10)) == code[10],
    roadrunner =>
      RegExp(r'^\d{12}$').hasMatch(code) &&
          _luhnCheck(code.substring(0, 11)) == code[11],
    other => RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(code),
  };

  /// A valid code built from [serial], for new labels and sample data.
  String codeFor(int serial) {
    final eight = (serial % 100000000).toString().padLeft(8, '0');
    final eleven = ((serial * 9973 + 31415926535) % 100000000000)
        .toString()
        .padLeft(11, '0');
    return switch (this) {
      swiftline => 'SW$eight${_swiftlineCheck(eight)}',
      kestrel => 'KP$eight${_kestrelCheck(eight)}KE',
      roadrunner => '$eleven${_luhnCheck(eleven)}',
      other => 'PX$eight',
    };
  }

  /// Weighted 3-1-3-1 sum, modulo 10.
  static String _swiftlineCheck(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      sum += int.parse(digits[i]) * (i.isEven ? 3 : 1);
    }
    return '${(10 - sum % 10) % 10}';
  }

  /// The international S10 postal check digit.
  static String _kestrelCheck(String digits) {
    const weights = [8, 6, 4, 2, 3, 5, 9, 7];
    var sum = 0;
    for (var i = 0; i < weights.length; i++) {
      sum += int.parse(digits[i]) * weights[i];
    }
    return switch (11 - sum % 11) {
      10 => '0',
      11 => '5',
      final digit => '$digit',
    };
  }

  static String _luhnCheck(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var digit = int.parse(digits[digits.length - 1 - i]);
      if (i.isEven) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    return '${(10 - sum % 10) % 10}';
  }
}

/// Uppercase without spaces and dashes.
String cleanCode(String input) =>
    input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

/// The carrier whose format matches [input]. [Carrier.other] when the code is
/// plausible but unknown, and null when it cannot be a tracking code.
Carrier? detectCarrier(String input) {
  final code = cleanCode(input);
  for (final carrier in Carrier.values) {
    if (carrier.accepts(code)) return carrier;
  }
  return null;
}

/// A hint when [input] looks like a known carrier but has a typing error.
String? codeWarning(String input) {
  final code = cleanCode(input);
  final looksLike = switch (code) {
    _ when RegExp(r'^SW\d{9}$').hasMatch(code) => Carrier.swiftline,
    _ when RegExp(r'^KP\d{9}KE$').hasMatch(code) => Carrier.kestrel,
    _ when RegExp(r'^\d{12}$').hasMatch(code) => Carrier.roadrunner,
    _ => null,
  };
  return looksLike == null || looksLike.accepts(code)
      ? null
      : 'Looks like ${looksLike.label}, but one digit seems wrong';
}
