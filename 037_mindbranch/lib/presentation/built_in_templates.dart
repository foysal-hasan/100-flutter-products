import 'package:mindbranch/core/core.dart';

import '../domain/library.dart';

/// Templates that ship with the app.
const builtInTemplates = [
  (
    Icons.grid_view_rounded,
    MapTemplate(
      id: 'swot',
      title: 'SWOT analysis',
      outline:
          'SWOT analysis\n  Strengths\n    What we do best\n  Weaknesses\n'
          '    What slows us down\n  Opportunities\n    Changes that help us\n'
          '  Threats\n    Changes that hurt us',
    ),
  ),
  (
    Icons.flag_outlined,
    MapTemplate(
      id: 'project',
      title: 'Project plan',
      outline:
          'Project plan\n  Goal\n    Measure of success\n  Milestones\n'
          '    [ ] First version\n    [ ] Launch\n  People\n    Owner\n'
          '    Reviewers\n  Risks\n  Budget',
    ),
  ),
  (
    Icons.groups_outlined,
    MapTemplate(
      id: 'meeting',
      title: 'Meeting notes',
      outline:
          'Meeting notes\n  Agenda\n  Decisions\n  Actions\n'
          '    [ ] Send summary\n  Questions',
    ),
  ),
  (
    Icons.help_outline_rounded,
    MapTemplate(
      id: 'five',
      title: 'Five Ws',
      outline: 'Five Ws\n  Who\n  What\n  When\n  Where\n  Why',
    ),
  ),
  (
    Icons.menu_book_rounded,
    MapTemplate(
      id: 'book',
      title: 'Book summary',
      outline:
          'Book summary\n  Characters\n  Plot\n    Beginning\n    Middle\n'
          '    End\n  Themes\n  Quotes\n  My view',
    ),
  ),
  (
    Icons.compare_arrows_rounded,
    MapTemplate(
      id: 'decision',
      title: 'Decision',
      outline:
          'Decision\n  Option A\n    For\n    Against\n  Option B\n    For\n'
          '    Against\n  Must have\n  [ ] Decide',
    ),
  ),
];
