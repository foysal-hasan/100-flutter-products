import 'package:invoicely/core/core.dart';

import '../cubits/business_cubit.dart';
import 'business_page.dart';
import 'catalogue_page.dart';

/// Core settings with the business profile and invoicing defaults.
class BusinessSettingsPage extends StatelessWidget {
  const BusinessSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BusinessCubit>();
    final business = cubit.state;
    return SettingsPage(
      appName: 'Invoicely',
      sections: [
        SettingsSection(
          title: 'Business',
          children: [
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(business.name),
              subtitle: const Text('Letterhead and payment details'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const BusinessPage()),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Catalogue'),
              subtitle: const Text('Saved services and prices'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CataloguePage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'New documents',
          children: [
            ListTile(
              title: const Text('Currency'),
              trailing: DropdownButton<String>(
                value: business.symbol,
                underline: const SizedBox.shrink(),
                items: [
                  for (final s in Business.symbols)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => cubit.save(business.copyWith(symbol: v)),
              ),
            ),
            ListTile(
              title: const Text('Tax rate'),
              trailing: DropdownButton<double>(
                value: business.taxPercent,
                underline: const SizedBox.shrink(),
                items: [
                  for (final t in <double>{
                    0,
                    5,
                    7.5,
                    10,
                    15,
                    19,
                    20,
                    25,
                    business.taxPercent,
                  })
                    DropdownMenuItem(
                      value: t,
                      child: Text(
                        '${Fmt.number(t, decimals: t % 1 == 0 ? 0 : 1)}%',
                      ),
                    ),
                ],
                onChanged: (v) => cubit.save(business.copyWith(taxPercent: v)),
              ),
            ),
            ListTile(
              title: const Text('Payment terms'),
              trailing: DropdownButton<int>(
                value: business.termDays,
                underline: const SizedBox.shrink(),
                items: [
                  for (final d in Business.termChoices)
                    DropdownMenuItem(value: d, child: Text('$d days')),
                ],
                onChanged: (v) => cubit.save(business.copyWith(termDays: v)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Clients, invoices and time stay on this device while the app runs with its built-in demo server.',
        'Invoicely never sends email. Marking a document as sent only records the date.',
        'Payments are recorded by you. No bank or card is connected.',
      ],
    );
  }
}
