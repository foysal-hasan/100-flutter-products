import 'package:posly/core/core.dart';

import '../../domain/access.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/ticket_parts.dart';
import 'audit_page.dart';
import 'drawer_page.dart';
import 'option_groups_page.dart';

class PoslySettingsPage extends StatelessWidget {
  const PoslySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final p = cubit.state;
    final isManager = p.role.isManager;
    return SettingsPage(
      appName: 'POSly',
      privacy: const [
        'Sales, customers and items are stored on this device while the demo backend is active.',
        'Card payments are simulated. The app never asks for or stores card numbers.',
        'Customers are saved with name, phone and purchases only. Delete them any time.',
        'Refunds, price changes and drawer actions are recorded with the name of the person.',
      ],
      sections: [
        SettingsSection(
          title: 'Register',
          children: [
            ChoiceSetting<Role>(
              icon: Icons.badge_outlined,
              title: 'Working as',
              values: Role.values,
              selected: p.role,
              labelOf: (r) => r.label,
              detailOf: (r) => r.description,
              onSelected: (r) => cubit.set(p.copyWith(role: r)),
            ),
            if (isManager) ...[
              ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: const Text('Shop and receipt'),
                subtitle: Text(p.shopName),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.sheet<void>((_) => const _ShopSheet()),
              ),
              ChoiceSetting<double>(
                icon: Icons.percent_rounded,
                title: 'Tax rate',
                values: const [0, 5, 7.5, 8, 10, 19, 20],
                selected: p.taxPercent,
                labelOf: formatPercent,
                onSelected: (t) {
                  cubit.set(p.copyWith(taxPercent: t));
                  ShopDesk.of(
                    context,
                  ).log('Settings', 'Set the tax rate to ${formatPercent(t)}');
                },
              ),
              ChoiceSetting<Currency>(
                icon: Icons.payments_outlined,
                title: 'Currency',
                values: Currency.values,
                selected: p.currency,
                labelOf: (c) => '${c.label} (${c.symbol})',
                onSelected: (c) => cubit.set(p.copyWith(currency: c)),
              ),
            ],
            SwitchListTile(
              secondary: const Icon(Icons.volunteer_activism_outlined),
              title: const Text('Offer tips on card payments'),
              value: p.askForTips,
              onChanged: (v) => cubit.set(p.copyWith(askForTips: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Manage',
          children: [
            const LinkSetting(
              icon: Icons.savings_outlined,
              title: 'Cash drawer and shifts',
              page: DrawerPage(),
            ),
            const LinkSetting(
              icon: Icons.tune_rounded,
              title: 'Item options',
              page: OptionGroupsPage(),
            ),
            if (isManager)
              const LinkSetting(
                icon: Icons.history_rounded,
                title: 'Audit trail',
                page: AuditPage(),
              ),
          ],
        ),
      ],
    );
  }
}

class _ShopSheet extends StatefulWidget {
  const _ShopSheet();

  @override
  State<_ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<_ShopSheet> {
  final _form = GlobalKey<FormState>();
  late final _preferences = context.read<PreferencesCubit>();
  late final _name = TextEditingController(text: _preferences.state.shopName);
  late final _footer = TextEditingController(
    text: _preferences.state.receiptFooter,
  );

  @override
  void dispose() {
    _name.dispose();
    _footer.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    _preferences.set(
      _preferences.state.copyWith(
        shopName: _name.text.trim(),
        receiptFooter: _footer.text.trim(),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Shop and receipt', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Shop name'),
          validator: Validators.required,
        ),
        TextFormField(
          controller: _footer,
          decoration: const InputDecoration(labelText: 'Line at the bottom'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
