import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/person.dart';

/// Multi-select list of teammates. Pops with the chosen ids.
class InviteePickerPage extends StatefulWidget {
  const InviteePickerPage({super.key, required this.selected});

  final List<String> selected;

  @override
  State<InviteePickerPage> createState() => _InviteePickerPageState();
}

class _InviteePickerPageState extends State<InviteePickerPage> {
  late final _selected = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Who is joining?')),
    body: CollectionView<Person>(
      empty: const EmptyState(
        icon: Icons.group_add_outlined,
        title: 'Your team is empty',
        message: 'Add people in the Team tab first.',
      ),
      builder: (context, all) {
        final query = _query.trim().toLowerCase();
        final people =
            all
                .where(
                  (p) => '${p.name} ${p.role} ${catalogCity(p.cityId).name}'
                      .toLowerCase()
                      .contains(query),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: SearchField(
                hint: 'Name, role or city',
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: people.length,
                itemBuilder: (context, i) {
                  final person = people[i];
                  return CheckboxListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    secondary: Avatar(person.name, size: 40),
                    title: Text(person.name),
                    subtitle: Text(
                      '${person.role}, ${catalogCity(person.cityId).name}',
                    ),
                    value: _selected.contains(person.id),
                    onChanged: (on) => setState(
                      () => on!
                          ? _selected.add(person.id)
                          : _selected.remove(person.id),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(
        onPressed: () => context.pop(_selected.toList()),
        child: Text(
          _selected.isEmpty ? 'Just me' : 'Invite ${_selected.length}',
        ),
      ),
    ),
  );
}
