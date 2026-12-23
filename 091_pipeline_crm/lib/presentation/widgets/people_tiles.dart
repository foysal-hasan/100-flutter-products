import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/company_page.dart';
import '../pages/contact_page.dart';
import 'lookups.dart';
import 'tone_pill.dart';

class ContactTile extends StatelessWidget {
  const ContactTile(this.contact, {super.key, this.showCompany = true});

  final Contact contact;
  final bool showCompany;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    onTap: () => context.push<void>(ContactPage(contactId: contact.id)),
    leading: Avatar(contact.name, size: 40),
    title: Text(
      contact.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.titleSmall,
    ),
    subtitle: Text(
      [
        contact.role,
        if (showCompany) ?context.company(contact.companyId)?.name,
      ].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
    trailing: contact.isDecisionMaker
        ? const TonePill('Decides', color: Color(0xFFB45309))
        : null,
  );
}

class CompanyLogo extends StatelessWidget {
  const CompanyLogo(this.company, {super.key, this.size = 40});

  final Company company;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(size * 0.26),
    ),
    child: Text(
      company.name.characters.first,
      style: context.text.titleLarge?.copyWith(
        fontSize: size * 0.46,
        color: context.colors.primary,
      ),
    ),
  );
}

class CompanyTile extends StatelessWidget {
  const CompanyTile(this.company, {super.key});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final summary = AccountSummary(
      company.id,
      context.watch<CollectionCubit<Deal>>().items,
    );
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      onTap: () => context.push<void>(CompanyPage(companyId: company.id)),
      leading: CompanyLogo(company),
      title: Text(
        company.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall,
      ),
      subtitle: Text(
        '${company.industry} · ${company.city}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(context.money(summary.open), style: context.text.titleSmall),
          Text(
            summary.isCustomer ? 'Customer' : 'Prospect',
            style: context.text.labelSmall?.copyWith(
              color: summary.isCustomer
                  ? const Color(0xFF059669)
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
