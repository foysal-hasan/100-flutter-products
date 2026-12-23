import 'package:skybound/core/core.dart';

import '../../domain/miles.dart';
import '../flyer_context.dart';
import 'booking_page.dart';
import 'settings_page.dart';
import 'traveller_form_page.dart';

/// Loyalty account, travel numbers and saved travellers.
class MilesPage extends StatelessWidget {
  const MilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watchMiles();
    final flights = context.watch<FlightCubit>();
    final now = DateTime.now();
    final flown = [
      for (final b in context.watch<BookingCubit>().items)
        if (!b.isCancelled)
          for (final l in b.legs)
            if (flights.byId(l.flightId) case final f?
                when f.arrivalAt(l.date).isBefore(now))
              f,
    ];
    final hours = flown.fold(0, (sum, f) => sum + f.duration) ~/ 60;
    final cities = {for (final f in flown) f.to};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Miles and more'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const FlyerSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _MemberCard(account),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              for (final (icon, value, label) in [
                (Icons.flight_rounded, '${flown.length}', 'Flights'),
                (Icons.schedule_rounded, '$hours', 'Hours up'),
                (Icons.place_outlined, '${cities.length}', 'Airports'),
              ])
                Expanded(
                  child: StatTile(icon: icon, label: label, value: value),
                ),
            ],
          ),
          const SectionHeader('Statement'),
          if (account.entries.isEmpty)
            const Text('Miles from your first flight will show up here.'),
          for (final e in account.entries.take(8))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(e.title),
              subtitle: Text(Fmt.date(e.date)),
              trailing: Text(
                '${e.miles > 0 ? '+' : ''}${Fmt.number(e.miles)}',
                style: context.text.titleSmall?.copyWith(
                  color: e.miles > 0
                      ? const Color(0xFF16A34A)
                      : context.colors.onSurface,
                ),
              ),
              onTap: () =>
                  context.push<void>(BookingPage(bookingId: e.bookingId)),
            ),
          SectionHeader(
            'Saved travellers',
            actionLabel: 'Add',
            onAction: () => context.push<void>(const TravellerFormPage()),
          ),
          for (final person in context.watch<TravellerCubit>().items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Avatar(person.name),
              title: Text(person.name),
              subtitle: Text(
                person.documentProblem(now) ?? 'Passport ${person.passport}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  context.push<void>(TravellerFormPage(traveller: person)),
            ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard(this.account);

  final MilesAccount account;

  List<Color> get _colors => switch (account.tier) {
    MilesTier.blue => const [Color(0xFF1E40AF), Color(0xFF3B6BE8)],
    MilesTier.silver => const [Color(0xFF475569), Color(0xFF94A3B8)],
    MilesTier.gold => const [Color(0xFF92600A), Color(0xFFE0A526)],
  };

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final next = account.nextTier;
    final white = context.text.bodyMedium?.copyWith(color: Colors.white);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _colors,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  account.tier.label,
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(Icons.flight_takeoff_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            Fmt.number(account.balance),
            style: context.text.displaySmall?.copyWith(color: Colors.white),
          ),
          Text('miles to spend', style: white),
          const SizedBox(height: 18),
          LinearProgressIndicator(
            value: account.tierProgress,
            minHeight: 6,
            color: Colors.white,
            backgroundColor: Colors.white30,
            borderRadius: BorderRadius.circular(9),
          ),
          const SizedBox(height: 8),
          Text(
            next == null
                ? 'Top tier reached'
                : '${Fmt.number(next.threshold - account.lifetime)} miles to '
                      '${next.label}',
            style: white,
          ),
          const SizedBox(height: 14),
          Text(
            name.toUpperCase(),
            style: context.text.labelLarge?.copyWith(
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
