import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../../domain/shift.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/ticket_cubit.dart';
import '../pages/payment_page.dart';
import 'blocks.dart';
import 'drawer_sheets.dart';
import 'form_fields.dart';
import 'park_sheet.dart';
import 'ticket_customer.dart';
import 'ticket_parts.dart';

/// Clears the ticket, with undo.
class TicketMenu extends StatelessWidget {
  const TicketMenu({super.key, this.onCleared});

  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TicketCubit>();
    return IconButton(
      tooltip: 'Clear ticket',
      onPressed: cubit.state.isEmpty
          ? null
          : () {
              final ticket = cubit.state;
              final source = cubit.source;
              cubit.clear();
              context.undoToast(
                source == null
                    ? 'Ticket cleared'
                    : 'Changes dropped, the open ticket is kept',
                () => cubit.restore(ticket, source),
              );
            },
      icon: const Icon(Icons.delete_outline_rounded),
    );
  }
}

/// Lines, customer, discount and totals of the current ticket.
class TicketView extends StatelessWidget {
  const TicketView({super.key, this.isPage = false});

  /// Opened as its own page rather than beside the menu.
  final bool isPage;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TicketCubit>();
    final ticket = cubit.state;
    if (ticket.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'The ticket is empty',
        message: isPage ? null : 'Tap items on the left.',
        actionLabel: isPage ? 'Back to the menu' : null,
        onAction: () => context.pop<void>(),
      );
    }
    final maxDiscount = context.role.maxDiscount;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.name.isEmpty
                          ? plural(ticket.itemCount, 'item')
                          : ticket.name,
                      style: context.text.titleLarge,
                    ),
                  ),
                  if (!isPage) const TicketMenu(),
                ],
              ),
              const SizedBox(height: 8),
              RowGroup(
                children: [for (final line in ticket.lines) _LineRow(line)],
              ),
              const SectionHeader('Customer'),
              const TicketCustomer(),
              const SectionHeader('Discount'),
              WrapChips<int>(
                values: [
                  for (final p in const [0, 5, 10, 15, 20, 50])
                    if (p <= maxDiscount || p == ticket.discountPercent) p,
                ],
                selected: ticket.discountPercent,
                labelOf: (p) => p == 0 ? 'None' : '$p%',
                onSelected: cubit.setDiscount,
              ),
              if (maxDiscount < 100) ...[
                const SizedBox(height: 6),
                Muted('Cashiers can give up to $maxDiscount%.'),
              ],
              const SizedBox(height: 18),
              TicketTotals(ticket),
            ],
          ),
        ),
        BottomBar(
          child: Row(
            spacing: 10,
            children: [
              OutlinedButton(
                onPressed: () => _park(context, cubit.source),
                child: const Text('Park'),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => _charge(context),
                  child: Text('Charge ${context.money(ticket.totalCents)}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _park(BuildContext context, OpenTicket? source) async {
    final parked = await context.sheet<bool>(
      (_) => ParkSheet(initialName: source?.ticket.name ?? ''),
    );
    if ((parked ?? false) && isPage && context.mounted) context.pop<void>();
  }

  void _charge(BuildContext context) {
    final isOpen = context.read<CollectionCubit<Shift>>().items.any(
      (s) => s.isOpen,
    );
    if (isOpen) {
      context.push<void>(const PaymentPage());
    } else {
      context.sheet<void>((_) => const OpenDrawerSheet());
    }
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.line);

  final TicketLine line;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TicketCubit>();
    final item = context.watch<CollectionCubit<Item>>().byId(line.itemId);
    final others = cubit.state.unitsOf(line.itemId) - line.quantity;
    final stock = item?.stock;
    final max = stock == null
        ? 999
        : (stock - others).clamp(line.quantity, 999);
    return InkWell(
      onTap: () => context.sheet<void>((_) => _NoteSheet(line)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name, style: context.text.titleSmall),
                  if (line.details.isNotEmpty)
                    Text(
                      line.details,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    context.money(line.totalCents),
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
            QuantityStepper(
              min: 0,
              max: max,
              value: line.quantity,
              onChanged: (q) => cubit.setQuantity(line.key, q),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet(this.line);

  final TicketLine line;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _note = TextEditingController(text: widget.line.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Note for ${widget.line.name}', style: context.text.titleLarge),
      TextField(
        controller: _note,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'No onions, extra hot'),
      ),
      FilledButton(
        onPressed: () {
          context.read<TicketCubit>().setNote(widget.line.key, _note.text);
          context.pop<void>();
        },
        child: const Text('Save note'),
      ),
    ],
  );
}
