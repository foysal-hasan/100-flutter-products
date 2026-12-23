import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/seats.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import 'station_picker_page.dart';

class RailSettingsPage extends StatelessWidget {
  const RailSettingsPage({super.key});

  Future<void> _pickHome(BuildContext context) async {
    final cubit = context.read<PreferencesCubit>();
    final id = await context.push<String>(
      const StationPickerPage(title: 'Home station'),
    );
    if (id != null) cubit.setHome(id);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'RailMate',
      sections: [
        SettingsSection(
          title: 'Travelling',
          children: [
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home station'),
              trailing: _Value(context.stationName(prefs.home)),
              onTap: () => _pickHome(context),
            ),
            _MenuTile<Railcard>(
              icon: Icons.percent_rounded,
              title: 'Discount',
              value: prefs.card,
              values: Railcard.values,
              labelOf: (c) => c.label,
              onChanged: cubit.setCard,
            ),
            _MenuTile<WalkingPace>(
              icon: Icons.directions_walk_rounded,
              title: 'Changing trains',
              value: prefs.pace,
              values: WalkingPace.values,
              labelOf: (p) => '${p.label}, ${p.minutes} min',
              onChanged: cubit.setPace,
            ),
            _MenuTile<SeatWish>(
              icon: Icons.event_seat_outlined,
              title: 'Seat I like',
              value: prefs.seat,
              values: SeatWish.values,
              labelOf: (s) => switch (s) {
                SeatWish.window => 'Window',
                SeatWish.aisle => 'Aisle',
                SeatWish.table => 'At a table',
                SeatWish.quiet => 'Quiet coach',
              },
              onChanged: cubit.setSeat,
            ),
          ],
        ),
      ],
      privacy: const [
        'Tickets and passes are stored with your account so you can use them '
            'on a new phone.',
        'Your home station, routes and recent searches are used only to plan '
            'trips.',
        'RailMate does not use your location.',
        'You can export or delete your data from this page at any time.',
      ],
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.titleSmall?.copyWith(color: context.colors.primary),
  );
}

class _MenuTile<T> extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: title,
    initialValue: value,
    onSelected: onChanged,
    itemBuilder: (_) => [
      for (final v in values) PopupMenuItem(value: v, child: Text(labelOf(v))),
    ],
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: _Value(labelOf(value)),
    ),
  );
}
