import 'package:taskflow/core/core.dart';

Json _item(
  String section,
  int? day,
  String title, [
  int estimate = 30,
  String priority = 'none',
]) => {
  'title': title,
  'dayOffset': day,
  'section': section,
  'estimate': estimate,
  'priority': priority,
};

final List<Json> mockTemplates = [
  {
    'id': 'tp1',
    'name': 'Product launch',
    'description': 'From final checks to the first week of feedback.',
    'color': 0xFF4F46E5,
    'items': [
      _item('Prepare', 0, 'Write the launch brief', 60, 'high'),
      _item('Prepare', 2, 'Prepare screenshots and copy', 120),
      _item('Prepare', 4, 'Brief the support team', 45),
      _item('Launch day', 7, 'Publish and announce', 60, 'high'),
      _item('Launch day', 7, 'Watch error reports', 90, 'medium'),
      _item('Follow up', 10, 'Collect the first feedback', 45),
      _item('Follow up', 14, 'Hold a retrospective', 60, 'medium'),
    ],
  },
  {
    'id': 'tp2',
    'name': 'Trip planning',
    'description': 'Everything to settle before you leave the house.',
    'color': 0xFF0284C7,
    'items': [
      _item('Book', 0, 'Set dates and budget', 30, 'high'),
      _item('Book', 3, 'Book transport', 45, 'high'),
      _item('Book', 5, 'Reserve a place to stay', 45),
      _item('Prepare', 18, 'Check passports and insurance', 20, 'medium'),
      _item('Prepare', 20, 'Pack', 60),
    ],
  },
  {
    'id': 'tp3',
    'name': 'New hire onboarding',
    'description': 'A calm first two weeks for someone joining the team.',
    'color': 0xFF0D9488,
    'items': [
      _item('Before day one', 0, 'Order laptop and accounts', 30, 'high'),
      _item('Before day one', 2, 'Choose a buddy', 10),
      _item('First week', 5, 'Welcome session', 60, 'high'),
      _item('First week', 6, 'Walk through the codebase', 90),
      _item('First week', 9, 'First small change shipped', 120),
      _item('Second week', 14, 'Feedback conversation', 45, 'medium'),
    ],
  },
  {
    'id': 'tp4',
    'name': 'Spring cleaning',
    'description': 'One room a day, a week in total.',
    'color': 0xFFEA580C,
    'items': [
      _item('Rooms', 0, 'Kitchen cupboards', 60),
      _item('Rooms', 1, 'Bathroom', 45),
      _item('Rooms', 2, 'Wardrobe: keep, give, bin', 90, 'medium'),
      _item('Rooms', 4, 'Living room and windows', 90),
      _item('Afterwards', 6, 'Drop off donations', 30),
    ],
  },
];
