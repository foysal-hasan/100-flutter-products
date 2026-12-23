import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../../domain/ticket.dart';
import 'preferences_cubit.dart';

/// The ticket on the register. New tickets start with the current tax rate.
class TicketCubit extends Cubit<Ticket> {
  TicketCubit(this._preferences)
    : super(Ticket(taxPercent: _preferences.state.taxPercent));

  final PreferencesCubit _preferences;

  /// Set while an open ticket is being edited.
  OpenTicket? _source;

  OpenTicket? get source => _source;

  Ticket get _blank => Ticket(taxPercent: _preferences.state.taxPercent);

  /// Adds one [item]. Returns false when there is not enough stock.
  bool add(
    Item item, {
    List<ItemOption> options = const [],
    int quantity = 1,
    String note = '',
  }) {
    if (!item.canAdd(state.unitsOf(item.id) + quantity - 1)) return false;
    final base = state.isEmpty && _source == null
        ? Ticket(
            taxPercent: _preferences.state.taxPercent,
            customerId: state.customerId,
            discountPercent: state.discountPercent,
          )
        : state;
    emit(
      base.add(
        TicketLine(
          itemId: item.id,
          name: item.name,
          priceCents: item.priceCents,
          quantity: quantity,
          options: options,
          note: note.trim(),
        ),
      ),
    );
    return true;
  }

  /// Something that is not on the menu.
  void addCustom(String name, int cents) => emit(
    state.add(
      TicketLine(
        itemId: 'custom',
        name: name.trim().isEmpty ? 'Custom amount' : name.trim(),
        priceCents: cents,
        quantity: 1,
      ),
    ),
  );

  void setQuantity(String key, int quantity) =>
      _emit(state.setQuantity(key, quantity));

  void setNote(String key, String note) => emit(state.setNote(key, note));

  void setDiscount(int percent) =>
      _emit(state.copyWith(discountPercent: percent.clamp(0, 100)));

  void setCustomer(String? customerId) => emit(state.withCustomer(customerId));

  void setReward({required bool isOn}) => emit(state.copyWith(hasReward: isOn));

  void resume(OpenTicket open) {
    _source = open;
    emit(open.ticket);
  }

  void restore(Ticket ticket, OpenTicket? source) {
    _source = source;
    emit(ticket);
  }

  void clear() {
    _source = null;
    emit(_blank);
  }

  /// Drops the reward when nothing is left to take it from.
  void _emit(Ticket next) =>
      emit(next.netCents == 0 ? next.copyWith(hasReward: false) : next);
}
