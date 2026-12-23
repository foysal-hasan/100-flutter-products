import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/gallery_prefs.dart';
import '../widgets/room_view.dart';
import 'print_checkout_page.dart';

/// Chooses size, paper, frame and quantity with a true-scale room preview.
class PrintPage extends StatefulWidget {
  const PrintPage({super.key, required this.artworkId});

  final String artworkId;

  @override
  State<PrintPage> createState() => _PrintPageState();
}

class _PrintPageState extends State<PrintPage> {
  PrintSize _size = PrintSize.medium;
  PrintPaper _paper = PrintPaper.matte;
  late PrintFrame _frame = context.read<GalleryPrefsCubit>().state.frame;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final work = context.watchGallery().artwork(widget.artworkId);
    if (work == null) return Scaffold(appBar: AppBar());
    final useInches = context.watch<GalleryPrefsCubit>().state.useInches;
    final quote = PrintQuote(
      size: _size,
      paper: _paper,
      frame: _frame,
      quantity: _quantity,
    );
    return Scaffold(
      appBar: AppBar(title: Text(work.title)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: () => context.push<void>(
              PrintCheckoutPage(
                work: work,
                size: _size,
                paper: _paper,
                frame: _frame,
                quantity: _quantity,
              ),
            ),
            child: Text('Continue, ${Fmt.money(quote.totalCents / 100)}'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          RoomView(recipe: work.recipe, frame: _frame, size: _size),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text('Size', style: context.text.titleMedium),
                const SizedBox(height: 10),
                ChoiceChips<PrintSize>(
                  values: PrintSize.values,
                  selected: _size,
                  labelOf: (s) => printSizeLabel(s, useInches: useInches),
                  onSelected: (s) => setState(() => _size = s),
                ),
                const SizedBox(height: 18),
                Text('Frame', style: context.text.titleMedium),
                const SizedBox(height: 10),
                ChoiceChips<PrintFrame>(
                  values: PrintFrame.values,
                  selected: _frame,
                  labelOf: (f) => f.label,
                  onSelected: (f) => setState(() => _frame = f),
                ),
                const SizedBox(height: 18),
                Text('Paper', style: context.text.titleMedium),
                const SizedBox(height: 10),
                ChoiceChips<PrintPaper>(
                  values: PrintPaper.values,
                  selected: _paper,
                  labelOf: (p) => p.label,
                  onSelected: (p) => setState(() => _paper = p),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${Fmt.money(quote.eachCents / 100)} each',
                            style: context.text.titleMedium,
                          ),
                          Text(
                            quote.discountCents > 0
                                ? '10% off for ${PrintQuote.bulkFrom} or more'
                                : '10% off from ${PrintQuote.bulkFrom} prints',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    QuantityStepper(
                      value: _quantity,
                      max: 20,
                      onChanged: (n) => setState(() => _quantity = n),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `50 x 59 cm`, or the nearest whole inches.
String printSizeLabel(PrintSize size, {required bool useInches}) => useInches
    ? '${(size.widthCm / 2.54).round()} x '
          '${(size.widthCm / 0.85 / 2.54).round()} in'
    : size.label;
