import 'package:salonly/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../salon.dart';

class SalonSettings extends StatelessWidget {
  const SalonSettings({super.key});

  void _setRole(BuildContext context, SalonRole role) {
    final cubit = context.read<PrefsCubit>();
    Navigator.of(context).popUntil((route) => route.isFirst);
    cubit.save(cubit.state.copyWith(role: role));
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final prefs = salon.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Salonly',
      sections: [
        SettingsSection(
          title: 'Use Salonly as',
          children: [
            RadioGroup<SalonRole>(
              groupValue: prefs.role,
              onChanged: (r) => _setRole(context, r!),
              child: Column(
                children: [
                  for (final r in SalonRole.values)
                    RadioListTile<SalonRole>(
                      value: r,
                      title: Text(r.label),
                      subtitle: Text(r.summary),
                    ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Booking',
          children: [
            ListTile(
              title: const Text('Favourite artist'),
              trailing: DropdownButton<String>(
                value: salon.artist(prefs.preferredArtist)?.id ?? '',
                underline: const SizedBox(),
                items: [
                  const DropdownMenuItem(value: '', child: Text('Anyone')),
                  for (final a in salon.artists)
                    DropdownMenuItem(value: a.id, child: Text(a.name)),
                ],
                onChanged: (id) =>
                    cubit.save(prefs.copyWith(preferredArtist: id)),
              ),
            ),
            ListTile(
              title: const Text('Remind me'),
              trailing: DropdownButton<int>(
                value: prefs.reminderHours,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 24, child: Text('1 day before')),
                  DropdownMenuItem(value: 48, child: Text('2 days before')),
                  DropdownMenuItem(value: 168, child: Text('1 week before')),
                ],
                onChanged: (h) => cubit.save(prefs.copyWith(reminderHours: h)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your visits, reviews and gift cards stay on this device in demo mode.',
        'Your artist sees the note you add to a booking.',
        'Allergy notes are visible to the salon team only.',
        'Salonly never stores card details. You pay at the front desk.',
      ],
    );
  }
}
