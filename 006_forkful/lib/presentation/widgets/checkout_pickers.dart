import 'package:forkful/core/core.dart';

import '../../domain/address.dart';
import '../../domain/clock.dart';
import '../../domain/delivery_slots.dart';
import '../../domain/payment_card.dart';
import '../../domain/restaurant.dart';
import '../formatting.dart';
import '../pages/address_form_page.dart';
import '../pages/card_form_page.dart';
import 'option_row.dart';

/// Result of [SlotSheet]; a null [time] means as soon as possible.
class SlotChoice {
  const SlotChoice(this.time);

  final DateTime? time;
}

class SlotSheet extends StatefulWidget {
  const SlotSheet({super.key, required this.restaurant, this.selected});

  final Restaurant restaurant;
  final DateTime? selected;

  @override
  State<SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<SlotSheet> {
  late final List<DateTime> _slots = deliverySlots(
    widget.restaurant,
    Clock.now(),
  );
  late DateTime _day =
      widget.selected?.dateOnly ??
      _slots.firstOrNull?.dateOnly ??
      Clock.now().dateOnly;

  @override
  Widget build(BuildContext context) {
    final open = widget.restaurant.isOpenAt(Clock.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('When should it arrive?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.lg),
        OptionGroupCard(
          children: [
            OptionRow(
              icon: Icons.bolt_rounded,
              title: 'As soon as possible',
              subtitle: open
                  ? 'About ${widget.restaurant.minutes} minutes'
                  : opensLabel(widget.restaurant),
              isError: !open,
              onTap: open ? () => context.pop(const SlotChoice(null)) : null,
              trailing: widget.selected == null && open
                  ? Icon(Icons.check_rounded, color: context.colors.primary)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<DateTime>(
          values: {for (final s in _slots) s.dateOnly}.toList(),
          selected: _day,
          labelOf: dayLabel,
          onSelected: (d) => setState(() => _day = d),
        ),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final slot in _slots.where((s) => s.isSameDay(_day)))
              ChoiceChip(
                label: Text(
                  Fmt.time(slot),
                  style: TextStyle(
                    color: slot == widget.selected
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: slot == widget.selected,
                onSelected: (_) => context.pop(SlotChoice(slot)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Pops with the id of the chosen address.
class AddressPicker extends StatelessWidget {
  const AddressPicker({super.key, this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Deliver to', style: context.text.headlineSmall),
      const SizedBox(height: Gap.lg),
      OptionGroupCard(
        children: [
          for (final a in context.watch<CollectionCubit<Address>>().items)
            OptionRow(
              icon: addressIcon(a.kind),
              title: a.label,
              subtitle: a.oneLine,
              onTap: () => context.pop(a.id),
              trailing: _Check(visible: a.id == selectedId),
            ),
          OptionRow(
            icon: Icons.add_rounded,
            title: 'Add an address',
            onTap: () => context.push<void>(const AddressFormPage()),
          ),
        ],
      ),
    ],
  );
}

const cashId = 'cash';

/// Pops with a card id or [cashId].
class PaymentPicker extends StatelessWidget {
  const PaymentPicker({super.key, this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Pay with', style: context.text.headlineSmall),
      const SizedBox(height: Gap.lg),
      OptionGroupCard(
        children: [
          for (final c in context.watch<CollectionCubit<PaymentCard>>().items)
            OptionRow(
              icon: Icons.credit_card_rounded,
              title: c.label,
              subtitle: c.isExpiredAt(Clock.now())
                  ? 'Expired ${c.expiry}'
                  : 'Valid to ${c.expiry}',
              isError: c.isExpiredAt(Clock.now()),
              onTap: c.isExpiredAt(Clock.now())
                  ? null
                  : () => context.pop(c.id),
              trailing: _Check(visible: c.id == selectedId),
            ),
          OptionRow(
            icon: Icons.payments_outlined,
            title: 'Cash',
            subtitle: 'Pay when it arrives',
            onTap: () => context.pop(cashId),
            trailing: _Check(visible: selectedId == cashId),
          ),
          OptionRow(
            icon: Icons.add_rounded,
            title: 'Add a card',
            onTap: () => context.push<void>(const CardFormPage()),
          ),
        ],
      ),
    ],
  );
}

class _Check extends StatelessWidget {
  const _Check({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: visible,
    child: Icon(Icons.check_rounded, color: context.colors.primary),
  );
}

IconData addressIcon(AddressKind kind) => switch (kind) {
  AddressKind.home => Icons.home_outlined,
  AddressKind.work => Icons.work_outline_rounded,
  AddressKind.other => Icons.place_outlined,
};
