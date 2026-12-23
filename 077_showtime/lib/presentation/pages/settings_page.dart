import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';
import 'cards_page.dart';

class ViewerSettingsPage extends StatelessWidget {
  const ViewerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ViewerPrefsCubit>();
    final prefs = cubit.state;
    final cinemas = context.watch<CollectionCubit<Cinema>>().items;
    return SettingsPage(
      appName: 'ShowTime',
      privacy: const [
        'Card numbers never leave the form. Only the last four digits and the '
            'expiry date are kept.',
        'Visits, reviews and points belong to your account. Reviews show your '
            'name to other viewers.',
        'Cancelled bookings stay in your history for refunds. Export or delete '
            'everything from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Going to the cinema',
          children: [
            ListTile(
              title: const Text('Home cinema'),
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 190),
                child: DropdownButton<String>(
                  value: cinemas.any((c) => c.id == prefs.homeCinemaId)
                      ? prefs.homeCinemaId
                      : null,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final c in cinemas)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) =>
                      cubit.save(prefs.copyWith(homeCinemaId: id)),
                ),
              ),
            ),
            ListTile(
              title: const Text('Best seats are'),
              trailing: DropdownButton<SeatPreference>(
                value: prefs.seats,
                underline: const SizedBox.shrink(),
                items: [
                  for (final p in SeatPreference.values)
                    DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(seats: v)),
              ),
            ),
            ListTile(
              title: const Text('Show reminders'),
              trailing: DropdownButton<int>(
                value: prefs.reminderHours,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 3, child: Text('3 hours before')),
                  DropdownMenuItem(value: 24, child: Text('1 day before')),
                  DropdownMenuItem(value: 48, child: Text('2 days before')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(reminderHours: v)),
              ),
            ),
            SwitchListTile(
              title: const Text('Cover spoilers in reviews'),
              value: prefs.hideSpoilers,
              onChanged: (v) => cubit.save(prefs.copyWith(hideSpoilers: v)),
            ),
            ListTile(
              title: const Text('Payment cards'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CardsPage()),
            ),
          ],
        ),
      ],
    );
  }
}
