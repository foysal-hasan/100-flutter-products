import 'package:invoicely/core/core.dart';

import '../../domain/document.dart';
import 'kit.dart';

/// Editable document line.
class LineDraft {
  LineDraft([LineItem? item])
    : description = TextEditingController(text: item?.description),
      quantity = TextEditingController(text: _plain(item?.quantity ?? 1)),
      rate = TextEditingController(text: item?.rate.toStringAsFixed(2)),
      taxable = item?.taxable ?? true;

  final TextEditingController description;
  final TextEditingController quantity;
  final TextEditingController rate;
  bool taxable;

  static String _plain(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : '$value';

  bool get isBlank =>
      description.text.trim().isEmpty && rate.text.trim().isEmpty;

  LineItem get value => LineItem(
    description: description.text.trim(),
    quantity: MoneyField.parse(quantity.text),
    rate: MoneyField.parse(rate.text),
    taxable: taxable,
  );

  void dispose() {
    description.dispose();
    quantity.dispose();
    rate.dispose();
  }
}

/// State shared by the invoice, estimate and recurring editors.
class TotalsDraft {
  TotalsDraft({Totals? totals, double taxPercent = 0})
    : lines = [
        for (final item in totals?.items ?? const <LineItem>[]) LineDraft(item),
        if (totals == null || totals.items.isEmpty) LineDraft(),
      ],
      tax = TextEditingController(
        text: LineDraft._plain(totals?.taxPercent ?? taxPercent),
      ),
      discount = TextEditingController(
        text: LineDraft._plain(totals?.discountPercent ?? 0),
      );

  final List<LineDraft> lines;
  final TextEditingController tax;
  final TextEditingController discount;

  Totals get value => Totals(
    items: [for (final line in lines) line.value],
    taxPercent: MoneyField.parse(tax.text),
    discountPercent: MoneyField.parse(discount.text),
  );

  void addItem(LineItem item) {
    if (lines.length == 1 && lines.single.isBlank) {
      lines.removeAt(0).dispose();
    }
    lines.add(LineDraft(item));
  }

  void dispose() {
    for (final line in lines) {
      line.dispose();
    }
    tax.dispose();
    discount.dispose();
  }
}
