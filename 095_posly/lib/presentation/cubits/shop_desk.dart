import 'package:posly/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/customer.dart';
import '../../domain/item.dart';
import '../../domain/sale.dart';
import '../../domain/shift.dart';
import '../../domain/ticket.dart';
import 'preferences_cubit.dart';
import 'ticket_cubit.dart';

extension ShiftContext on BuildContext {
  /// The running drawer session, if any.
  Shift? get openShift =>
      watch<CollectionCubit<Shift>>().items.where((s) => s.isOpen).firstOrNull;
}

/// Use cases that keep sales, stock, points, drawer and audit trail in step.
class ShopDesk {
  ShopDesk.of(BuildContext context)
    : _items = context.read<CollectionCubit<Item>>(),
      _sales = context.read<CollectionCubit<Sale>>(),
      _customers = context.read<CollectionCubit<Customer>>(),
      _shifts = context.read<CollectionCubit<Shift>>(),
      _open = context.read<CollectionCubit<OpenTicket>>(),
      _audit = context.read<CollectionCubit<AuditEntry>>(),
      _ticket = context.read<TicketCubit>(),
      _preferences = context.read<PreferencesCubit>(),
      actor = context.read<AccountCubit>().state.user?.name ?? 'You';

  final CollectionCubit<Item> _items;
  final CollectionCubit<Sale> _sales;
  final CollectionCubit<Customer> _customers;
  final CollectionCubit<Shift> _shifts;
  final CollectionCubit<OpenTicket> _open;
  final CollectionCubit<AuditEntry> _audit;
  final TicketCubit _ticket;
  final PreferencesCubit _preferences;
  final String actor;

  /// [cents] in the shop's currency.
  String format(int cents) => _preferences.state.money(cents);

  void log(String area, String summary) => _audit.add(
    AuditEntry(
      id: newId(),
      area: area,
      actor: actor,
      summary: summary,
      at: DateTime.now(),
    ),
  );

  /// Stores the paid ticket, then updates stock and loyalty points. Returns
  /// null, and keeps the ticket, when the sale could not be saved.
  Future<Sale?> completeSale(PaymentPlan plan) async {
    final ticket = _ticket.state;
    final source = _ticket.source;
    final sale = Sale(
      id: newId(),
      number: nextSaleNumber(_sales.items),
      ticket: ticket,
      payments: plan.payments,
      date: DateTime.now(),
      staff: actor,
      shiftId: _shifts.items.where((s) => s.isOpen).firstOrNull?.id ?? '',
    );
    if (!await _sales.add(sale)) return null;
    _ticket.clear();
    if (source != null) await _open.remove(source.id);
    await _moveStock({
      for (final l in ticket.lines) l.itemId: ticket.unitsOf(l.itemId),
    });
    final customer = _customers.byId(ticket.customerId ?? '');
    if (customer != null) await _customers.update(customer.afterSale(ticket));
    return sale;
  }

  Future<void> refund(
    Sale sale, {
    required Map<String, int> units,
    required PaymentMethod method,
    required String reason,
    required bool restock,
  }) async {
    final cents = sale.refundAmount(units);
    final refund = Refund(
      units: units,
      cents: cents,
      method: method,
      reason: reason,
      staff: actor,
      at: DateTime.now(),
    );
    if (!await _sales.update(sale.withRefund(refund))) return;
    log(
      'Sales',
      'Refunded ${format(cents)} on sale ${sale.number}: ${reason.toLowerCase()}',
    );
    if (restock) {
      final returned = <String, int>{};
      for (final l in sale.ticket.lines) {
        final count = units[l.key] ?? 0;
        returned[l.itemId] = (returned[l.itemId] ?? 0) - count;
      }
      await _moveStock(returned);
    }
    final customer = _customers.byId(sale.ticket.customerId ?? '');
    if (customer != null) {
      await _customers.update(customer.afterRefund(cents, sale.ticket));
    }
  }

  Future<void> _moveStock(Map<String, int> sold) async {
    for (final MapEntry(:key, :value) in sold.entries) {
      final item = _items.byId(key);
      if (item != null && item.stock != null && value != 0) {
        await _items.update(item.sold(value));
      }
    }
  }

  /// Puts the current ticket aside under [name].
  Future<void> parkTicket(String name) async {
    final source = _ticket.source;
    final open = OpenTicket(
      id: source?.id ?? newId(),
      ticket: _ticket.state.copyWith(name: name.trim()),
      openedAt: source?.openedAt ?? DateTime.now(),
      staff: source?.staff ?? actor,
    );
    final saved = await (source == null ? _open.add(open) : _open.update(open));
    if (saved) _ticket.clear();
  }

  Future<void> discardOpenTicket(OpenTicket open) async {
    if (await _open.remove(open.id)) {
      log(
        'Tickets',
        'Discarded the open ticket ${open.ticket.name}, ${format(open.ticket.totalCents)}',
      );
    }
  }

  Future<void> saveItem(Item item) async {
    final before = _items.byId(item.id);
    final saved = await (before == null
        ? _items.add(item)
        : _items.update(item));
    if (!saved) return;
    log(
      'Items',
      before == null
          ? 'Added ${item.name}'
          : before.priceCents != item.priceCents
          ? 'Changed ${item.name} to ${format(item.priceCents)}'
          : before.stock != item.stock
          ? 'Set the stock of ${item.name} to ${item.stock ?? 'untracked'}'
          : 'Edited ${item.name}',
    );
  }

  Future<void> openShift(int floatCents) async {
    if (_shifts.items.any((s) => s.isOpen)) return;
    final opened = await _shifts.add(
      Shift(
        id: newId(),
        openedAt: DateTime.now(),
        openedBy: actor,
        floatCents: floatCents,
      ),
    );
    if (opened) log('Drawer', 'Opened the drawer with ${format(floatCents)}');
  }

  Future<void> moveCash(Shift shift, int cents, String reason) async {
    final moved = await _shifts.update(
      shift.addMovement(
        CashMovement(
          cents: cents,
          reason: reason,
          staff: actor,
          at: DateTime.now(),
        ),
      ),
    );
    if (moved) {
      log(
        'Drawer',
        '${cents < 0 ? 'Took out' : 'Added'} ${format(cents.abs())}: ${reason.toLowerCase()}',
      );
    }
  }

  Future<void> closeShift(Shift shift, int countedCents, String note) async {
    final closed = shift.close(
      countedCents: countedCents,
      by: actor,
      at: DateTime.now(),
      note: note.trim(),
    );
    if (!await _shifts.update(closed)) return;
    final difference = DrawerSummary(closed, _sales.items).varianceCents!;
    log(
      'Drawer',
      'Closed the drawer, ${difference == 0 ? 'no difference' : '${format(difference.abs())} ${difference < 0 ? 'short' : 'over'}'}',
    );
  }
}
