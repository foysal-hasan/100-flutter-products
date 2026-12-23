import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_prefs.dart';
import '../widgets/room_view.dart';
import 'order_page.dart';

class PrintCheckoutPage extends StatefulWidget {
  const PrintCheckoutPage({
    super.key,
    required this.work,
    required this.size,
    required this.paper,
    required this.frame,
    required this.quantity,
  });

  final Artwork work;
  final PrintSize size;
  final PrintPaper paper;
  final PrintFrame frame;
  final int quantity;

  @override
  State<PrintCheckoutPage> createState() => _PrintCheckoutPageState();
}

class _PrintCheckoutPageState extends State<PrintCheckoutPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<AccountCubit>().state.user?.name,
  );
  late final _address = TextEditingController(
    text: context.read<GalleryPrefsCubit>().state.address,
  );
  bool _isPlacing = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _place(PrintQuote quote) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _isPlacing = true);
    final prefs = context.read<GalleryPrefsCubit>();
    final order = PrintOrder(
      id: newId(),
      artworkId: widget.work.id,
      size: widget.size,
      paper: widget.paper,
      frame: widget.frame,
      quantity: widget.quantity,
      totalCents: quote.totalCents,
      placedAt: DateTime.now(),
      recipient: _name.text.trim(),
      address: _address.text.trim(),
    );
    final isSaved = await context.read<CollectionCubit<PrintOrder>>().add(
      order,
    );
    if (!mounted) return;
    if (!isSaved) {
      setState(() => _isPlacing = false);
      return;
    }
    prefs.save(prefs.state.copyWith(address: order.address));
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPage(id: order.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = PrintQuote(
      size: widget.size,
      paper: widget.paper,
      frame: widget.frame,
      quantity: widget.quantity,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: _isPlacing ? null : () => _place(quote),
            child: Text(
              _isPlacing
                  ? 'Placing order...'
                  : 'Place order, ${Fmt.money(quote.totalCents / 100)}',
            ),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                SizedBox(
                  width: 92,
                  child: FramedArt(
                    recipe: widget.work.recipe,
                    frame: widget.frame,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.work.title, style: context.text.titleLarge),
                      Text(
                        '${widget.size.label}, ${widget.paper.label}\n'
                        '${widget.frame.label}, ${widget.quantity} '
                        '${widget.quantity == 1 ? 'print' : 'prints'}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Recipient'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              maxLines: 2,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v?.trim().length ?? 0) < 8 ? 'Enter the full address' : null,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 26),
            for (final (label, cents) in [
              ('Prints', quote.itemsCents),
              if (quote.discountCents > 0) ('Discount', -quote.discountCents),
              ('Shipping', quote.shippingCents),
              ('Total', quote.totalCents),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: label == 'Total'
                            ? context.text.titleLarge
                            : context.text.bodyLarge,
                      ),
                    ),
                    Text(
                      cents == 0 ? 'Free' : Fmt.money(cents / 100),
                      style: label == 'Total'
                          ? context.text.titleLarge
                          : context.text.bodyLarge,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'You can cancel until printing starts, 12 hours after ordering. '
              'This demo takes no payment.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
