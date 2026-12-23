import 'package:helpdesk/core/core.dart';

import '../domain/people.dart';
import '../domain/sla.dart';
import '../domain/ticket.dart';
import '../domain/ticket_view.dart';
import 'mappers.dart';
import 'seed_library.dart';
import 'seed_tickets.dart';

DateTime _daysAgo(int days) => DateTime.now().subtract(Duration(days: days));

Customer _customer(
  int number,
  String name,
  String company,
  Plan plan,
  int days, [
  String note = '',
]) => Customer(
  id: 'c$number',
  name: name,
  email:
      '${name.split(' ').first.toLowerCase()}@'
      '${company.split(' ').first.toLowerCase()}.example',
  company: company,
  plan: plan,
  since: _daysAgo(days),
  phone: '+1 555 01${number.toString().padLeft(2, '0')}',
  note: note,
);

final _customers = [
  _customer(
    1,
    'Priya Nand',
    'Loomcraft Textiles',
    Plan.enterprise,
    910,
    'Contract includes a one hour call-back. Ring before noon.',
  ),
  _customer(2, 'Owen Castell', 'Castell Joinery', Plan.starter, 120),
  _customer(
    3,
    'Lena Brandt',
    'Nordlicht Studio',
    Plan.growth,
    540,
    'Prefers written answers in full sentences, no phone calls.',
  ),
  _customer(4, 'Diego Marin', 'Marin Logistics', Plan.enterprise, 760),
  _customer(5, 'Sana Iqbal', 'Paperkite Schools', Plan.growth, 330),
  _customer(6, 'Noah Lindqvist', 'Fjordworks', Plan.enterprise, 1210),
  _customer(7, 'Grace Oduya', 'Oduya Dental', Plan.starter, 45),
  _customer(8, 'Tomas Riel', 'Rielto Cycles', Plan.growth, 610),
  _customer(9, 'Hana Mori', 'Mori Ceramics', Plan.starter, 210),
  _customer(10, 'Felix Amadi', 'Harbour Freight Co', Plan.growth, 480),
  _customer(11, 'Ruth Calder', 'Calder Press', Plan.starter, 95),
  _customer(12, 'Marek Zielin', 'Zielin Robotics', Plan.enterprise, 1005),
  _customer(13, 'Amira Haddad', 'Olive Row Market', Plan.growth, 275),
  _customer(14, 'Jonas Weir', 'Weir Surveying', Plan.starter, 12),
];

const _agents = [
  Agent(id: meId, name: DemoAccount.name, team: Topic.technical),
  Agent(id: 'a2', name: 'Mara Ellison', team: Topic.technical, capacity: 6),
  Agent(id: 'a3', name: 'Theo Park', team: Topic.billing),
  Agent(id: 'a4', name: 'Ines Duarte', team: Topic.account, capacity: 7),
  Agent(id: 'a5', name: 'Kofi Boateng', team: Topic.feedback, online: false),
  Agent(id: 'a6', name: 'Yuki Tan', team: Topic.billing, capacity: 5),
];

final MockSeed mockSeed = {
  'tickets': seedTickets().map(ticketToJson).toList(),
  'customers': _customers.map(customerToJson).toList(),
  'agents': _agents.map(agentToJson).toList(),
  'macros': seedMacros.map(macroToJson).toList(),
  'articles': seedArticles().map(articleToJson).toList(),
  'policies': SlaPolicy.defaults.map(policyToJson).toList(),
  'views': [
    viewToJson(
      const TicketView(
        id: 'v1',
        name: 'Billing, high+',
        priorities: {Priority.urgent, Priority.high},
        topics: {Topic.billing},
      ),
    ),
  ],
};
