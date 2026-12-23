enum FieldKey {
  username('Username'),
  password('Password', isSecret: true),
  website('Website'),
  otpSecret('One-time code key', isSecret: true),
  network('Network name'),
  cardholder('Name on card'),
  cardNumber('Card number', isSecret: true),
  expiry('Expires (MM/YY)'),
  cvv('Security code', isSecret: true),
  pin('PIN', isSecret: true),
  fullName('Full name'),
  email('Email'),
  phone('Phone'),
  address('Address', isLong: true),
  documentNumber('Document number', isSecret: true),
  note('Note', isLong: true);

  const FieldKey(this.label, {this.isSecret = false, this.isLong = false});

  final String label;

  /// Hidden until the user asks to see it.
  final bool isSecret;
  final bool isLong;
}

enum ItemKind {
  login(
    'Login',
    [
      FieldKey.username,
      FieldKey.password,
      FieldKey.website,
      FieldKey.otpSecret,
      FieldKey.note,
    ],
    required: [FieldKey.username, FieldKey.password],
  ),
  card(
    'Card',
    [
      FieldKey.cardholder,
      FieldKey.cardNumber,
      FieldKey.expiry,
      FieldKey.cvv,
      FieldKey.pin,
      FieldKey.note,
    ],
    required: [FieldKey.cardNumber, FieldKey.expiry],
  ),
  identity(
    'Identity',
    [
      FieldKey.fullName,
      FieldKey.email,
      FieldKey.phone,
      FieldKey.address,
      FieldKey.documentNumber,
      FieldKey.expiry,
      FieldKey.note,
    ],
    required: [FieldKey.fullName],
  ),
  wifi(
    'Wi-Fi',
    [FieldKey.network, FieldKey.password, FieldKey.note],
    required: [FieldKey.network, FieldKey.password],
  ),
  note('Secure note', [FieldKey.note], required: [FieldKey.note]);

  const ItemKind(this.label, this.fields, {required this.required});

  final String label;
  final List<FieldKey> fields;
  final List<FieldKey> required;
}
