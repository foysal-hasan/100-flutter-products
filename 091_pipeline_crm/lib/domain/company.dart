import 'package:pipeline_crm/core/core.dart';

import 'deal.dart';

enum CompanySize {
  small('1–50'),
  medium('51–250'),
  large('251–1,000'),
  enterprise('1,000+');

  const CompanySize(this.label);

  final String label;
}

class Company extends Entity {
  const Company({
    required this.id,
    required this.name,
    required this.industry,
    required this.city,
    required this.size,
  });

  @override
  final String id;
  final String name;
  final String industry;
  final String city;
  final CompanySize size;

  bool matches(String query) =>
      '$name $industry $city'.toLowerCase().contains(query.toLowerCase());

  @override
  List<Object?> get props => [id, name, industry, city, size];
}

/// Commercial relationship with one company.
class AccountSummary {
  AccountSummary(String companyId, Iterable<Deal> all)
    : deals = all.where((d) => d.companyId == companyId).toList()
        ..sort((a, b) => b.value.compareTo(a.value));

  final List<Deal> deals;

  double get won => _sum((d) => d.stage == DealStage.won);
  double get open => _sum((d) => d.stage.isOpen);
  int get openCount => deals.where((d) => d.stage.isOpen).length;
  bool get isCustomer => deals.any((d) => d.stage == DealStage.won);

  double _sum(bool Function(Deal) test) =>
      deals.where(test).fold(0, (sum, d) => sum + d.value);
}
