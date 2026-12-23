import 'package:velour/core/core.dart';

import '../../domain/bag.dart';
import '../../domain/garment.dart';
import '../../domain/order.dart';
import '../cubits/bag_cubit.dart';
import '../house_desk.dart';
import '../widgets/house_widgets.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'checkout_page.dart';
import 'garment_page.dart';

class BagPage extends StatefulWidget {
  const BagPage({super.key});

  @override
  State<BagPage> createState() => _BagPageState();
}

class _BagPageState extends State<BagPage> {
  final _code = TextEditingController();
  OrderKind _kind = OrderKind.purchase;
  double _rate = 0;
  String? _codeError;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _applyCode() {
    final rate = promoRate(_code.text);
    setState(() {
      _rate = rate ?? 0;
      _codeError = rate == null ? 'This code is not valid' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lines = context.watch<BagCubit>().items;
    final garments = context.watch<CollectionCubit<Garment>>();
    final trialBlock = trialProblem(
      lines,
      context.watch<CollectionCubit<Order>>().items,
      DateTime.now(),
    );
    final isTrial = _kind == OrderKind.trial && trialBlock == null;
    final problems = {
      for (final line in lines)
        line.id: ?lineProblem(line, lines, garments.byId(line.garmentId)),
    };
    final summary = BagSummary.of(lines, discountRate: _rate);
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: const Text('Your bag')),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Nothing here yet',
              message: 'Buy a piece, or try up to four at home for a week.',
              actionLabel: 'Browse the shop',
              onAction: () => Navigator.of(context).canPop()
                  ? context.pop<void>()
                  : AppShell.goTo(context, 1),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final line in lines)
                  _BagTile(
                    line,
                    problem: problems[line.id],
                    canTailor:
                        !isTrial &&
                        (garments.byId(line.garmentId)?.cut.canBeTailored ??
                            false),
                  ),
                const ChapterTitle('How would you like it?'),
                OptionRow(
                  title: 'Buy now',
                  detail: 'Tailoring available, 14 days to return',
                  isSelected: !isTrial,
                  onTap: () => setState(() => _kind = OrderKind.purchase),
                ),
                OptionRow(
                  title: 'Try at home',
                  detail:
                      trialBlock ??
                      'Seven days with a mirror you trust. Pay only for what '
                          'you keep.',
                  isSelected: isTrial,
                  onTap: trialBlock == null
                      ? () => setState(() => _kind = OrderKind.trial)
                      : null,
                ),
                if (isTrial)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'To pay today',
                            style: context.text.titleLarge,
                          ),
                        ),
                        Text(Fmt.money(0), style: context.text.titleLarge),
                      ],
                    ),
                  )
                else ...[
                  const SizedBox(height: Gap.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Gap.sm,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _code,
                          textCapitalization: TextCapitalization.characters,
                          onSubmitted: (_) => _applyCode(),
                          decoration: InputDecoration(
                            hintText: 'Client code',
                            errorText: _codeError,
                            helperText: _rate > 0
                                ? '${Fmt.percent(_rate)} off garments'
                                : 'Try ATELIER',
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _applyCode,
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.lg),
                  SummaryRows(
                    subtotal: summary.subtotal,
                    discount: summary.discount,
                    shipping: summary.shipping,
                    total: summary.total,
                  ),
                ],
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: problems.isNotEmpty
                      ? null
                      : () => context.push<void>(
                          CheckoutPage(
                            kind: isTrial
                                ? OrderKind.trial
                                : OrderKind.purchase,
                            discountRate: _rate,
                          ),
                        ),
                  child: Text(
                    problems.isNotEmpty
                        ? 'Remove unavailable pieces first'
                        : isTrial
                        ? 'Request trial box'
                        : 'Checkout',
                  ),
                ),
              ],
            ),
    );
  }
}

class _BagTile extends StatelessWidget {
  const _BagTile(this.line, {required this.problem, required this.canTailor});

  final BagLine line;
  final String? problem;
  final bool canTailor;

  Future<void> _remove(BuildContext context) async {
    final bag = context.read<BagCubit>();
    if (!await bag.remove(line.id) || !context.mounted) return;
    showUndo(context, '${line.name} removed', () => bag.add(line));
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          InkWell(
            onTap: () => context.push<void>(
              GarmentPage(garmentId: line.garmentId, colour: line.colour),
            ),
            child: ProductThumb(
              garmentId: line.garmentId,
              colour: line.colour,
              width: 84,
              height: 112,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        line.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${line.name}',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _remove(context),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                Text(
                  problem ?? line.variant,
                  style: context.text.bodyMedium?.copyWith(
                    color: problem == null
                        ? context.colors.onSurfaceVariant
                        : context.colors.error,
                  ),
                ),
                const SizedBox(height: 6),
                Text(Fmt.money(line.unitPrice), style: context.text.titleSmall),
                if (canTailor || line.isTailored)
                  InkWell(
                    onTap: () => context.read<BagCubit>().update(
                      line.tailored(isTailored: !line.isTailored),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        spacing: 6,
                        children: [
                          Icon(
                            line.isTailored
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 20,
                          ),
                          Flexible(
                            child: Text(
                              'Tailor to me, '
                              '${Fmt.money(StorePolicy.tailoringFee, decimals: 0)}',
                              style: context.text.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
