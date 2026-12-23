import 'package:pipeline_crm/core/core.dart';

Json _company(
  String id,
  String name,
  String industry,
  String city,
  String size,
) => {'id': id, 'name': name, 'industry': industry, 'city': city, 'size': size};

Json _contact(
  String id,
  String name,
  String company,
  String role, [
  bool decides = false,
]) => {
  'id': id,
  'name': name,
  'companyId': company,
  'role': role,
  'email': '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
  'phone': '+1 555 01${id.substring(1).padLeft(2, '0')}',
  'isDecisionMaker': decides,
};

final List<Json> seedCompanies = [
  _company('o1', 'Halden Logistics', 'Transport', 'Portland', 'large'),
  _company('o2', 'Brightstack Storage', 'Warehousing', 'Denver', 'medium'),
  _company('o3', 'Cedar Clinics', 'Healthcare', 'Boise', 'large'),
  _company('o4', 'Fern & Field Retail', 'Retail', 'Seattle', 'medium'),
  _company('o5', 'Tallow Foods', 'Food production', 'Omaha', 'medium'),
  _company('o6', 'Northwind Solar Co-op', 'Energy', 'Tucson', 'small'),
  _company('o7', 'Lantern Hotels', 'Hospitality', 'Savannah', 'large'),
  _company('o8', 'Quarry Bank', 'Finance', 'Chicago', 'enterprise'),
  _company('o9', 'Ridgeline Orchards', 'Agriculture', 'Yakima', 'small'),
  _company('o10', 'Kiln & Clay Studios', 'Education', 'Asheville', 'small'),
  _company('o11', 'Orbell Machinery', 'Manufacturing', 'Dayton', 'large'),
  _company('o12', 'Westmere College', 'Education', 'Madison', 'enterprise'),
  _company('o13', 'Harbour Row Living', 'Real estate', 'Baltimore', 'medium'),
];

final List<Json> seedContacts = [
  _contact('c1', 'Nadia Rowe', 'o1', 'Head of Operations', true),
  _contact('c2', 'Marcus Vale', 'o2', 'Warehouse Director', true),
  _contact('c3', 'Priya Sandhu', 'o3', 'Practice Manager', true),
  _contact('c4', 'Owen Tierney', 'o4', 'Digital Lead'),
  _contact('c5', 'Lucia Moreno', 'o5', 'Finance Manager', true),
  _contact('c6', 'Henrik Aas', 'o6', 'Technical Director', true),
  _contact('c7', 'Amara Obi', 'o7', 'Guest Experience Lead'),
  _contact('c8', 'Theo Lindqvist', 'o8', 'Security Officer'),
  _contact('c9', 'Bram Kessler', 'o1', 'Fleet Planner'),
  _contact('c10', 'Sofia Renner', 'o8', 'Head of Infrastructure', true),
  _contact('c11', 'Caleb Whitlow', 'o9', 'Orchard Manager', true),
  _contact('c12', 'Juno Park', 'o10', 'Studio Owner', true),
  _contact('c13', 'Dmitri Volkov', 'o11', 'Aftermarket Lead'),
  _contact('c14', 'Helen Ashby', 'o12', 'Facilities Director', true),
  _contact('c15', 'Tara Quill', 'o4', 'Store Operations'),
  _contact('c16', 'Mateo Ruiz', 'o6', 'Crew Coordinator'),
  _contact('c17', 'Ines Holloway', 'o13', 'Property Director', true),
  _contact('c18', 'Peter Lau', 'o12', 'Library Services'),
];

final List<Json> seedMembers = [
  {'id': 'me', 'name': 'You', 'target': 90000},
  {'id': 'm2', 'name': 'Rhea Castell', 'target': 120000},
  {'id': 'm3', 'name': 'Jonas Pryce', 'target': 110000},
  {'id': 'm4', 'name': 'Mina Osei', 'target': 60000},
];
