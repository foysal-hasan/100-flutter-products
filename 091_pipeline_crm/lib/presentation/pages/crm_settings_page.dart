import 'package:pipeline_crm/core/core.dart';

import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import 'audit_page.dart';
import 'catalog_page.dart';
import 'team_page.dart';

class CrmSettingsPage extends StatelessWidget {
  const CrmSettingsPage({super.key});

  Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T) label,
    String Function(T)? detail,
    required ValueChanged<T> onPicked,
  }) => context.sheet<void>(
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: sheet.text.titleLarge),
        const SizedBox(height: 8),
        for (final value in values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label(value)),
            subtitle: detail == null ? null : Text(detail(value)),
            trailing: value == selected
                ? Icon(Icons.check_rounded, color: sheet.colors.primary)
                : null,
            onTap: () {
              onPicked(value);
              sheet.pop<void>();
            },
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final p = cubit.state;
    return SettingsPage(
      appName: 'Pipeline CRM',
      privacy: const [
        'Deals, contacts and notes are stored on this device while the demo backend is active.',
        'The app never places calls, sends email or reads your address book.',
        'Every change is recorded in the audit trail with the name of the person who made it.',
        'Exports stay on your clipboard until you paste them somewhere.',
      ],
      sections: [
        SettingsSection(
          title: 'Selling',
          children: [
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Working as'),
              subtitle: Text(p.role.label),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pick<Role>(
                context,
                title: 'Working as',
                values: Role.values,
                selected: p.role,
                label: (r) => r.label,
                detail: (r) => r.description,
                onPicked: (r) => cubit.set(p.copyWith(role: r)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Currency'),
              subtitle: Text('${p.currency.label} (${p.currency.symbol})'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pick<Currency>(
                context,
                title: 'Currency',
                values: Currency.values,
                selected: p.currency,
                label: (c) => '${c.label} (${c.symbol})',
                onPicked: (c) => cubit.set(p.copyWith(currency: c)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Quotes stay valid'),
              subtitle: Text('${p.quoteValidity} days'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pick<int>(
                context,
                title: 'Quotes stay valid',
                values: const [14, 30, 60, 90],
                selected: p.quoteValidity,
                label: (d) => '$d days',
                onPicked: (d) => cubit.set(p.copyWith(quoteValidity: d)),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.hourglass_bottom_rounded),
              title: const Text('Alert me about idle deals'),
              value: p.idleAlerts,
              onChanged: (v) => cubit.set(p.copyWith(idleAlerts: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Workspace',
          children: [
            _Link(
              Icons.leaderboard_outlined,
              'Team and targets',
              () => context.push<void>(const TeamPage()),
            ),
            _Link(
              Icons.sell_outlined,
              'Price list',
              () => context.push<void>(const CatalogPage()),
            ),
            _Link(
              Icons.history_rounded,
              'Audit trail',
              () => context.push<void>(const AuditPage()),
            ),
          ],
        ),
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.icon, this.title, this.onTap);

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
