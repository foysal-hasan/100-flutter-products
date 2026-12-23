import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/billing.dart';
import '../widgets/care_context.dart';
import '../widgets/layout.dart';
import '../widgets/portrait.dart';
import '../widgets/home_sections.dart';
import '../widgets/visit_card.dart';
import 'bills_page.dart';
import 'care_settings_page.dart';
import 'check_in_page.dart';
import 'notices_page.dart';
import 'patients_page.dart';
import 'visit_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = unreadNotices(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${context.patientName('me')}'),
        actions: [
          IconButton(
            tooltip: 'Updates',
            onPressed: () => context.push<void>(const NoticesPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const CareSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Appointment>(
        builder: (context, all) {
          final now = DateTime.now();
          final upcoming = all.where((a) => a.isUpcoming(now)).toList()
            ..sort((a, b) => a.start.compareTo(b.start));
          final due = outstanding(context.bills);
          final saved = context.doctors.where((d) => d.isSaved).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              if (upcoming.isEmpty)
                const _NothingPlanned()
              else
                _NextVisit(visit: upcoming.first),
              const SizedBox(height: 14),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: _Shortcut(
                      icon: Icons.receipt_long_outlined,
                      title: due == 0 ? 'All paid' : Fmt.money(due),
                      subtitle: due == 0 ? 'Bills' : 'to pay',
                      color: context.colors.tertiary,
                      onTap: () => context.push<void>(const BillsPage()),
                    ),
                  ),
                  Expanded(
                    child: _Shortcut(
                      icon: Icons.group_outlined,
                      title: '${context.patients.length} people',
                      subtitle: 'Family and insurance',
                      color: context.colors.primary,
                      onTap: () => context.push<void>(const PatientsPage()),
                    ),
                  ),
                ],
              ),
              const SectionHeader('Find a doctor'),
              const SpecialtyGrid(),
              if (saved.isNotEmpty) ...[
                const SectionHeader('Your doctors'),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 12,
                    children: [
                      for (final doctor in saved)
                        SavedDoctorCard(doctor: doctor),
                    ],
                  ),
                ),
              ],
              if (upcoming.length > 1) ...[
                SectionHeader(
                  'Later',
                  actionLabel: 'All visits',
                  onAction: () => AppShell.goTo(context, 2),
                ),
                for (final visit in upcoming.skip(1).take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: VisitCard(visit: visit),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _NextVisit extends StatelessWidget {
  const _NextVisit({required this.visit});

  final Appointment visit;

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(visit.doctorId);
    if (doctor == null) return const SizedBox();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? const Color(0xFF115E59) : context.colors.primary;
    const onColor = Colors.white;
    final canCheckIn = visit.canCheckIn(DateTime.now());
    return AppCard(
      color: color,
      padding: const EdgeInsets.all(18),
      onTap: () => context.push<void>(VisitPage(visitId: visit.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next visit',
                      style: context.text.labelLarge?.copyWith(color: onColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      friendlyTime(visit.start),
                      style: context.text.headlineSmall?.copyWith(
                        color: onColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doctor.name}\n${visit.mode == VisitMode.video ? 'Video visit' : context.clinicOf(doctor)?.name ?? ''}',
                      style: context.text.bodyMedium?.copyWith(color: onColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Portrait(doctor: doctor, size: 84),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: onColor,
                foregroundColor: color,
              ),
              onPressed: () => context.push<void>(
                canCheckIn
                    ? CheckInPage(visit: visit)
                    : VisitPage(visitId: visit.id),
              ),
              child: Text(
                canCheckIn
                    ? 'Check in online'
                    : visit.isCheckedIn
                    ? 'Checked in, see details'
                    : 'See details',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NothingPlanned extends StatelessWidget {
  const _NothingPlanned();

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('No visits planned', style: context.text.titleLarge),
        const SizedBox(height: 4),
        const Text('When did you last have a check-up?'),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => AppShell.goTo(context, 1),
          child: const Text('Find a doctor'),
        ),
      ],
    ),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TintedIcon(icon, color: color, size: 40),
        const SizedBox(height: 12),
        Text(title, style: context.text.titleMedium),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
