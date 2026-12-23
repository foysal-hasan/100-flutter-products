import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/guest.dart';
import '../actions.dart';
import '../formatting.dart';
import 'guest_form_page.dart';

class GuestsPage extends StatelessWidget {
  const GuestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<CollectionCubit<Booking>>().items.where(
      (b) => !b.isCancelled,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Good company')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push<void>(const GuestFormPage()),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: const Text('New guest'),
      ),
      body: CollectionView<Guest>(
        empty: const EmptyState(
          icon: Icons.people_outline_rounded,
          title: 'Nobody here yet',
          message: 'Add friends once and never forget an allergy again.',
        ),
        builder: (context, guests) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          itemCount: guests.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, i) {
            final g = guests[i];
            final meals = bookings.where((b) => b.guestIds.contains(g.id));
            return AppCard(
              padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
              onTap: () => context.push<void>(GuestFormPage(existing: g)),
              child: Row(
                spacing: Gap.md,
                children: [
                  Avatar(g.name, size: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(g.name, style: context.text.titleMedium),
                        Text(
                          [
                            countLabel(meals.length, 'table'),
                            if (g.note.isNotEmpty) g.note,
                          ].join('  ·  '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        if (g.needs.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [for (final n in g.needs) Pill(n)],
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${g.name}',
                    onPressed: () => context.removeWithUndo<Guest>(g, g.name),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
