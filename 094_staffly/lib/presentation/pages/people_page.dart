import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../widgets/person_bits.dart';
import 'department_page.dart';
import 'employee_form_page.dart';
import 'employee_page.dart';
import 'org_chart_page.dart';

class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _search = TextEditingController();
  var _query = '';
  var _department = 'Everyone';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('People'),
      actions: [
        IconButton(
          tooltip: 'Departments',
          onPressed: () => context.push<void>(const DepartmentsPage()),
          icon: const Icon(Icons.workspaces_outline),
        ),
        IconButton(
          tooltip: 'Organisation chart',
          onPressed: () => context.push<void>(const OrgChartPage()),
          icon: const Icon(Icons.account_tree_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    floatingActionButton: context.access.isHr
        ? FloatingActionButton.extended(
            heroTag: 'add_employee',
            onPressed: () => context.push<void>(const EmployeeFormPage()),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add'),
          )
        : null,
    body: CollectionView<Employee>(
      builder: (context, _) {
        final visible =
            context.employees
                .where(
                  (e) =>
                      e.matches(_query) &&
                      (_department == 'Everyone' ||
                          e.department == _department),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SearchField(
                      controller: _search,
                      hint: 'Name, role or city',
                      onChanged: (q) => setState(() => _query = q.trim()),
                    ),
                  ),
                  ChoiceChips<String>(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    values: const ['Everyone', ...departments],
                    selected: _department,
                    onSelected: (d) => setState(() => _department = d),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            if (visible.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.person_search_rounded,
                  title: 'No one found',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    _search.clear();
                    setState(() {
                      _query = '';
                      _department = 'Everyone';
                    });
                  },
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 200,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: visible.length,
                itemBuilder: (_, i) => _PersonCard(visible[i]),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _PersonCard extends StatelessWidget {
  const _PersonCard(this.employee);

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final presence = context.presence(employee.id);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(EmployeePage(employeeId: employee.id)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PresenceAvatar(employee, size: 60),
          const SizedBox(height: 10),
          Text(
            employee.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            employee.role,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          DepartmentPill(employee.department),
          const SizedBox(height: 6),
          Text(
            presence == Presence.away
                ? 'On leave'
                : '${presence.label} · ${employee.city}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
