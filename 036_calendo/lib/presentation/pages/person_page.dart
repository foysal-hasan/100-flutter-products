import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/recurrence.dart';
import '../calendar_context.dart';
import '../widgets/contact_form.dart';
import '../widgets/event_widgets.dart';
import 'find_time_page.dart';

/// A contact with shared events and their usual busy hours.
class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.contactId});

  final String contactId;

  Future<void> _remove(BuildContext context, Contact contact) async {
    final cubit = context.read<CollectionCubit<Contact>>();
    context
      ..undoable('${contact.name} removed', () => cubit.add(contact))
      ..pop<void>();
    await cubit.remove(contact.id);
  }

  @override
  Widget build(BuildContext context) {
    final contact = context.watch<CollectionCubit<Contact>>().byId(contactId);
    if (contact == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This person was removed',
        ),
      );
    }
    final now = DateTime.now();
    final shared = context
        .occurrences(addDays(now, -60), addDays(now, 60))
        .where(
          (e) => e.guests.containsKey(contactId) || e.organizerId == contactId,
        )
        .toList();
    final upcoming = shared.where((e) => e.end.isAfter(now)).toList();
    final past = shared.where((e) => !e.end.isAfter(now)).toList().reversed;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit person',
            onPressed: () =>
                context.sheet<void>((_) => ContactForm(contact: contact)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove person',
            onPressed: () => _remove(context, contact),
            icon: const Icon(Icons.person_remove_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              Avatar(contact.name, size: 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: context.text.headlineSmall),
                    Text(
                      [
                        if (contact.role.isNotEmpty) contact.role,
                        contact.email,
                      ].join('\n'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () =>
                context.push<void>(FindTimePage(guestIds: {contactId})),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Find a time together'),
          ),
          if (contact.busy.isNotEmpty) ...[
            const SectionHeader('Usually busy'),
            _BusyWeek(contact: contact),
          ],
          const SectionHeader('Coming up together'),
          if (upcoming.isEmpty)
            const AppCard(child: Text('Nothing planned yet')),
          for (final e in upcoming.take(5)) EventRow(event: e, showDate: true),
          if (past.isNotEmpty) ...[
            const SectionHeader('Recently'),
            for (final e in past.take(5)) EventRow(event: e, showDate: true),
          ],
        ],
      ),
    );
  }
}

/// Working week with busy hours shaded, from 08:00 to 18:00.
class _BusyWeek extends StatelessWidget {
  const _BusyWeek({required this.contact});

  final Contact contact;

  static const _from = 8 * 60;
  static const _to = 18 * 60;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 8,
      children: [
        for (var day = 1; day <= 5; day++)
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  weekdayNames[day - 1],
                  style: context.text.labelMedium,
                ),
              ),
              Expanded(
                child: Container(
                  height: 18,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Stack(
                      children: [
                        for (final b in contact.busy)
                          if (b.weekday == day)
                            Positioned(
                              left:
                                  (b.from - _from) /
                                  (_to - _from) *
                                  constraints.maxWidth,
                              width:
                                  (b.to - b.from) /
                                  (_to - _from) *
                                  constraints.maxWidth,
                              top: 0,
                              bottom: 0,
                              child: ColoredBox(
                                color: context.colors.primary.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        Row(
          children: [
            const SizedBox(width: 40),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final hour in const [8, 13, 18])
                    Text(
                      context.clock(DateTime(2000, 1, 1, hour)),
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
