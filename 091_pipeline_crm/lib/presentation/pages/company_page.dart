import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/deal_card.dart';
import '../widgets/lookups.dart';
import '../widgets/people_tiles.dart';
import 'company_form_page.dart';
import 'contact_form_page.dart';

class CompanyPage extends StatelessWidget {
  const CompanyPage({super.key, required this.companyId});

  final String companyId;

  @override
  Widget build(BuildContext context) {
    final company = context.company(companyId);
    if (company == null) return Scaffold(appBar: AppBar());
    final summary = AccountSummary(
      companyId,
      context.watch<CollectionCubit<Deal>>().items,
    );
    final contacts = context
        .watch<CollectionCubit<Contact>>()
        .items
        .where((c) => c.companyId == companyId)
        .toList();
    final canCreate = context.access.canCreate;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (canCreate)
            IconButton(
              tooltip: 'Edit company',
              onPressed: () =>
                  context.push<String>(CompanyFormPage(company: company)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            spacing: 16,
            children: [
              CompanyLogo(company, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name, style: context.text.headlineSmall),
                    Text(
                      '${company.industry} · ${company.city}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${company.size.label} employees',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Won in total',
                  value: context.money(summary.won),
                  color: const Color(0xFF059669),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: '${summary.openCount} open',
                  value: context.money(summary.open),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Status',
                  value: summary.isCustomer ? 'Customer' : 'Prospect',
                ),
              ),
            ],
          ),
          SectionHeader(
            'People (${contacts.length})',
            actionLabel: canCreate ? 'Add contact' : null,
            onAction: () =>
                context.push<String>(ContactFormPage(companyId: companyId)),
          ),
          if (contacts.isEmpty)
            const AppCard(child: Text('Nobody added yet.'))
          else
            RowGroup(
              children: [
                for (final c in contacts) ContactTile(c, showCompany: false),
              ],
            ),
          SectionHeader('Deals (${summary.deals.length})'),
          if (summary.deals.isEmpty)
            const AppCard(child: Text('No deals with this company yet.'))
          else
            RowGroup(children: [for (final d in summary.deals) DealRow(d)]),
        ],
      ),
    );
  }
}
