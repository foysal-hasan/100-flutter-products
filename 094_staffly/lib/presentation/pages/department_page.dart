import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';

class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.employees;
    final away = awayOn(DateTime.now(), context.leave);
    return Scaffold(
      appBar: AppBar(title: const Text('Departments')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          for (final d in departments)
            if (all.where((e) => e.department == d).toList() case final team
                when team.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DepartmentCard(
                  name: d,
                  team: team,
                  away: team.where((e) => away.containsKey(e.id)).length,
                ),
              ),
        ],
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({
    required this.name,
    required this.team,
    required this.away,
  });

  final String name;
  final List<Employee> team;
  final int away;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(DepartmentPage(name: name)),
    child: Row(
      spacing: 14,
      children: [
        IconTile(
          Icons.workspaces_rounded,
          color: departmentColor(name),
          size: 46,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.titleMedium),
              Muted(
                '${plural(team.length, 'person', 'people')}${away == 0 ? '' : ', $away away'}',
              ),
            ],
          ),
        ),
        SizedBox(
          width: 28.0 + 20 * (team.length.clamp(1, 4) - 1),
          height: 28,
          child: Stack(
            children: [
              for (final (i, e) in team.take(4).indexed)
                Positioned(left: i * 20, child: Avatar(e.name, size: 28)),
            ],
          ),
        ),
      ],
    ),
  );
}

class DepartmentPage extends StatelessWidget {
  const DepartmentPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final team = context.employees.where((e) => e.department == name).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final ids = {for (final e in team) e.id};
    final leave = context.leave.where((r) => ids.contains(r.employeeId));
    final years = team.isEmpty
        ? 0.0
        : team.fold<int>(0, (s, e) => s + now.difference(e.joined).inDays) /
              team.length /
              365.25;
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'People', value: '${team.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Away today',
                  value: '${awayOn(now, leave).length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Avg. years',
                  value: years.toStringAsFixed(1),
                ),
              ),
            ],
          ),
          const SectionHeader('Next two weeks'),
          AppCard(
            child: BarChart(
              height: 120,
              color: departmentColor(name),
              points: [
                for (var i = 0; i < 14; i++)
                  if (DateTime(now.year, now.month, now.day + i) case final d
                      when d.weekday < 6)
                    ChartPoint(
                      '${d.day}',
                      (team.length - awayOn(d, leave).length).toDouble(),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Muted('People available per working day.'),
          const SectionHeader('Team'),
          RowGroup(children: [for (final e in team) PersonTile(e)]),
        ],
      ),
    );
  }
}
