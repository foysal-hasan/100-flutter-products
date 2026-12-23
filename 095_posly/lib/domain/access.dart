enum Role {
  cashier('Cashier', 'Sells, runs the drawer, discounts up to 10%'),
  manager('Manager', 'Also refunds, larger discounts, items and prices');

  const Role(this.label, this.description);

  final String label;
  final String description;

  bool get isManager => this == manager;

  int get maxDiscount => isManager ? 100 : 10;
}
