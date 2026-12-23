import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../../domain/team.dart';

/// Resolves related records during build.
extension Lookups on BuildContext {
  Company? company(String id) => watch<CollectionCubit<Company>>().byId(id);

  Contact? contact(String id) => watch<CollectionCubit<Contact>>().byId(id);

  Deal? deal(String id) => watch<CollectionCubit<Deal>>().byId(id);

  /// Team member name; the signed-in user appears under the account name.
  String memberName(String id) => id == currentMemberId
      ? watch<AccountCubit>().state.user?.name ?? 'You'
      : watch<CollectionCubit<Member>>().byId(id)?.name ?? 'Former member';
}

extension CompanyNames on BuildContext {
  /// Snapshot for use outside build.
  Map<String, String> companyNames() => {
    for (final c in read<CollectionCubit<Company>>().items) c.id: c.name,
  };
}
