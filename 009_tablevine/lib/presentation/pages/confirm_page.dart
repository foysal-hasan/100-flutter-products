import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/guest.dart';
import '../../domain/venue.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/booking_terms.dart';
import '../widgets/guest_picker.dart';
import 'success_page.dart';

/// Seating, company and occasion for a chosen time.
class ConfirmPage extends StatefulWidget {
  const ConfirmPage({
    super.key,
    required this.venue,
    required this.slot,
    required this.party,
    this.existing,
  });

  final Venue venue;
  final TableSlot slot;
  final int party;
  final Booking? existing;

  @override
  State<ConfirmPage> createState() => _ConfirmPageState();
}

class _ConfirmPageState extends State<ConfirmPage> {
  late SeatingArea _area = _initialArea();
  late Occasion _occasion = widget.existing?.occasion ?? Occasion.none;
  late final Set<String> _guests = {...?widget.existing?.guestIds};
  late final _note = TextEditingController(text: widget.existing?.note);
  bool _saving = false;

  SeatingArea _initialArea() {
    final areas = widget.slot.areas;
    final outdoor = context.read<PreferencesCubit>().state.preferOutdoor;
    return areas.where((a) => a.name == widget.existing?.area).firstOrNull ??
        areas.where((a) => a.isOutdoor == outdoor).firstOrNull ??
        areas.first;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(List<Guest> company) async {
    final cubit = context.read<CollectionCubit<Booking>>();
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    final at = widget.slot.time;
    final minutes = sittingMinutes(widget.party);
    final clash = cubit.items
        .where(
          (b) =>
              b.id != existing?.id && !b.isCancelled && b.overlaps(at, minutes),
        )
        .firstOrNull;
    if (clash != null) {
      final keep = await context.confirm(
        title: 'You have other plans',
        message:
            '${clash.venueName} is booked for ${dateTimeLabel(clash.at)}. '
            'Keep both?',
        action: 'Keep both',
      );
      if (!keep || !mounted) return;
    }
    final guestIds = [for (final g in company) g.id];
    final booking =
        existing?.change(
          at: at,
          party: widget.party,
          area: _area.name,
          minutes: minutes,
          occasion: _occasion,
          note: _note.text.trim(),
          guestIds: guestIds,
        ) ??
        Booking(
          id: newId(),
          reference: nextReference(cubit.items),
          venueId: widget.venue.id,
          venueName: widget.venue.name,
          at: at,
          minutes: minutes,
          party: widget.party,
          area: _area.name,
          createdAt: Clock.now(),
          occasion: _occasion,
          note: _note.text.trim(),
          guestIds: guestIds,
          depositPerGuest: widget.venue.depositPerGuest,
          freeCancelHours: widget.venue.freeCancelHours,
        );
    setState(() => _saving = true);
    final saved = existing == null
        ? await cubit.add(booking)
        : await cubit.update(booking);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(
        builder: (_) =>
            SuccessPage(bookingId: booking.id, isUpdate: existing != null),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Guest>>().items;
    final company = all.where((g) => _guests.contains(g.id)).toList();
    final own = context.select((PreferencesCubit c) => c.state.needs);
    final needs = tableNeeds(company, own);
    final tooMany = company.length > widget.party - 1;
    return Scaffold(
      appBar: AppBar(title: Text(widget.venue.name)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _saving || tooMany ? null : () => _save(company),
          child: Text(
            tooMany
                ? 'More guests than seats'
                : _saving
                ? 'Saving'
                : widget.existing == null
                ? 'Confirm booking'
                : 'Save changes',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            dateTimeLabel(widget.slot.time),
            style: context.text.headlineMedium,
          ),
          Text(
            'Table for ${widget.party}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Where would you like to sit?'),
          ChoiceChips<SeatingArea>(
            values: widget.slot.areas,
            selected: _area,
            labelOf: (a) => a.isOutdoor ? '${a.name} (outside)' : a.name,
            onSelected: (a) => setState(() => _area = a),
          ),
          if (widget.party > 1) ...[
            SectionHeader(
              'Who is coming?',
              actionLabel: 'Choose',
              onAction: () async {
                final picked = await context.sheet<Set<String>>(
                  (_) => GuestPicker(selected: _guests, max: widget.party - 1),
                );
                if (picked == null) return;
                setState(
                  () => _guests
                    ..clear()
                    ..addAll(picked),
                );
              },
            ),
            GuestStrip(guests: company),
          ],
          if (needs.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            NeedsBanner(needs: needs),
          ],
          const SectionHeader('Any occasion?'),
          ChoiceChips<Occasion>(
            values: Occasion.values,
            selected: _occasion,
            labelOf: (o) => o.label,
            onSelected: (o) => setState(() => _occasion = o),
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _note,
            maxLength: 160,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note for the restaurant',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.sm),
          BookingTerms(
            party: widget.party,
            at: widget.slot.time,
            depositPerGuest:
                widget.existing?.depositPerGuest ??
                widget.venue.depositPerGuest,
            freeCancelHours:
                widget.existing?.freeCancelHours ??
                widget.venue.freeCancelHours,
          ),
        ],
      ),
    );
  }
}
