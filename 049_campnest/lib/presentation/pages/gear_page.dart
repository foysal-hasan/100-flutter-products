import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/packing.dart';
import '../widgets/bits.dart';
import 'essentials_page.dart';
import 'packing_page.dart';

/// Packing progress per upcoming trip plus the reusable essentials.
class GearPage extends StatelessWidget {
  const GearPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gear = context.watch<CollectionCubit<GearItem>>().items;
    final essentials = gear.where((g) => g.isEssential).toList();
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Packing')),
      body: CollectionView<Booking>(
        builder: (context, all) {
          final trips = all.where((b) {
            final phase = b.phase(now);
            return phase == BookingPhase.upcoming ||
                phase == BookingPhase.staying;
          }).toList()..sort((a, b) => a.dates.start.compareTo(b.dates.start));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              if (trips.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: EmptyState(
                    icon: Icons.backpack_outlined,
                    title: 'No trips to pack for',
                    message: 'A list appears here when you book a stay.',
                  ),
                ),
              for (final b in trips)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TripPack(
                    booking: b,
                    gear: gear.where((g) => g.bookingId == b.id).toList(),
                    now: now,
                  ),
                ),
              SectionHeader(
                'Your essentials',
                actionLabel: 'Edit',
                onAction: () => context.push<void>(const EssentialsPage()),
              ),
              AppCard(
                onTap: () => context.push<void>(const EssentialsPage()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Added to every new list, together with what the plot, '
                      'season and site call for.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final e in essentials) Pill(e.name)],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TripPack extends StatelessWidget {
  const _TripPack({
    required this.booking,
    required this.gear,
    required this.now,
  });

  final Booking booking;
  final List<GearItem> gear;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final packed = gear.where((g) => g.packed).length;
    final ratio = gear.isEmpty ? 0.0 : packed / gear.length;
    return AppCard(
      onTap: () => context.push<void>(PackingPage(booking: booking)),
      child: Row(
        children: [
          ProgressRing(
            value: ratio,
            size: 68,
            thickness: 7,
            color: context.colors.tertiary,
            child: gear.isEmpty
                ? const Icon(Icons.add_rounded)
                : Text(Fmt.percent(ratio), style: context.text.titleSmall),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.siteName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge,
                ),
                Text(
                  gear.isEmpty
                      ? 'Tap to build a list'
                      : packed == gear.length
                      ? 'All packed'
                      : '${gear.length - packed} of ${gear.length} left',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'in ${booking.daysUntil(now)} days',
            style: context.text.labelLarge,
          ),
        ],
      ),
    );
  }
}

/// Adds an item to a trip list or to the essentials.
class GearForm extends StatefulWidget {
  const GearForm({super.key, this.bookingId = ''});

  final String bookingId;

  @override
  State<GearForm> createState() => _GearFormState();
}

class _GearFormState extends State<GearForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _group = gearGroups.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final duplicate = context.read<CollectionCubit<GearItem>>().items.any(
      (g) => g.bookingId == widget.bookingId && g.name.toLowerCase() == name,
    );
    return duplicate ? 'Already on the list' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<GearItem>>().add(
      GearItem(
        id: newId(),
        name: _name.text.trim(),
        group: _group,
        bookingId: widget.bookingId,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Add an item', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Item'),
        ),
        ChoiceChips<String>(
          values: gearGroups,
          selected: _group,
          onSelected: (g) => setState(() => _group = g),
        ),
        FilledButton(onPressed: _save, child: const Text('Add item')),
      ],
    ),
  );
}

void removeGear(BuildContext context, GearItem item) {
  final cubit = context.read<CollectionCubit<GearItem>>()..remove(item.id);
  showUndo(context, '${item.name} removed', () => cubit.add(item));
}
