enum Role {
  clerk('Stock clerk', 'Moves stock, counts and receives deliveries'),
  manager('Stock manager', 'Also places orders, posts counts, edits items'),
  auditor('Auditor', 'Sees everything, changes nothing');

  const Role(this.label, this.description);

  final String label;
  final String description;

  /// Record movements, count shelves, receive goods and draft orders.
  bool get canOperate => this != auditor;

  /// Place and cancel orders, post counts, reverse movements and edit items,
  /// suppliers and locations.
  bool get canManage => this == manager;
}
