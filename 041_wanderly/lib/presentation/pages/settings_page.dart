import 'package:wanderly/core/core.dart';

import '../../domain/currency.dart';
import '../cubits/preferences_cubit.dart';

class TravelSettingsPage extends StatelessWidget {
  const TravelSettingsPage({super.key});

  Future<void> _pickPassport(BuildContext context, DateTime? current) async {
    final cubit = context.read<PreferencesCubit>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Passport expiry date',
      initialDate: current ?? DateTime(now.year + 5, now.month, now.day),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 11),
    );
    if (picked != null) cubit.setPassportExpiry(picked);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Wanderly',
      sections: [
        SettingsSection(
          title: 'Travel',
          children: [
            _MenuTile<String>(
              icon: Icons.payments_outlined,
              title: 'Default currency',
              value: prefs.currency,
              values: [for (final c in Currencies.all) c.code],
              labelOf: (code) => code,
              onChanged: cubit.setCurrency,
            ),
            _MenuTile<int>(
              icon: Icons.notifications_active_outlined,
              title: 'Remind me before a trip',
              value: prefs.reminderDays,
              values: const [3, 7, 14, 30],
              labelOf: (days) => '$days days',
              onChanged: cubit.setReminderDays,
            ),
            _MenuTile<int>(
              icon: Icons.wb_twilight_rounded,
              title: 'My days start at',
              value: prefs.dayStart,
              values: const [6, 7, 8, 9, 10, 11],
              labelOf: (hour) => '${hour.toString().padLeft(2, '0')}:00',
              onChanged: cubit.setDayStart,
            ),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Passport expires'),
              subtitle: Text(
                prefs.passportExpiry == null
                    ? 'Add it to get a six-month warning'
                    : Fmt.date(prefs.passportExpiry!),
              ),
              trailing: prefs.passportExpiry == null
                  ? const Icon(Icons.add_rounded)
                  : IconButton(
                      tooltip: 'Clear passport date',
                      onPressed: () => cubit.setPassportExpiry(null),
                      icon: const Icon(Icons.close_rounded),
                    ),
              onTap: () => _pickPassport(context, prefs.passportExpiry),
            ),
          ],
        ),
      ],
      privacy: const [
        'Trips, bookings and expenses are stored with your account and are '
            'never sold or shared with advertisers.',
        'Your passport expiry date stays on this device. Wanderly never asks '
            'for the passport number.',
        'People you add to a trip are only names. They are not contacted.',
        'You can export or delete everything from this page at any time.',
      ],
    );
  }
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
      trailing: Text(
        labelOf(value),
        style: context.text.titleSmall?.copyWith(color: context.colors.primary),
      ),
    ),
  );
}
