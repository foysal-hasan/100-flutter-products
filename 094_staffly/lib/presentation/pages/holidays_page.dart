import 'package:staffly/core/core.dart';

import '../../domain/leave_request.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Public holidays. They never count as leave.
class HolidaysPage extends StatelessWidget {
  const HolidaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final isHr = context.access.isHr;
    return Scaffold(
      appBar: AppBar(title: const Text('Public holidays')),
      floatingActionButton: isHr
          ? FloatingActionButton.extended(
              heroTag: 'new_holiday',
              onPressed: () =>
                  context.sheet<void>((_) => const _HolidaySheet()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Holiday'),
            )
          : null,
      body: CollectionView<PublicHoliday>(
        builder: (context, items) {
          final cubit = context.read<CollectionCubit<PublicHoliday>>();
          final upcoming = items.where((h) => !h.date.isBefore(today)).toList()
            ..sort((a, b) => a.date.compareTo(b.date));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              RowGroup(
                children: [
                  for (final h in upcoming)
                    InfoTile(
                      leading: IconTile(
                        Icons.celebration_outlined,
                        color: context.colors.tertiary,
                      ),
                      title: h.name,
                      subtitle: Fmt.pattern('EEEE, d MMMM y', h.date),
                      trailing: isHr
                          ? IconButton(
                              tooltip: 'Remove ${h.name}',
                              onPressed: () {
                                cubit.remove(h.id);
                                context.undoToast(
                                  '${h.name} removed',
                                  () => cubit.add(h),
                                );
                              },
                              icon: const Icon(Icons.close_rounded, size: 20),
                            )
                          : null,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HolidaySheet extends StatefulWidget {
  const _HolidaySheet();

  @override
  State<_HolidaySheet> createState() => _HolidaySheetState();
}

class _HolidaySheetState extends State<_HolidaySheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  var _date = DateTime.now().dateOnly;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<PublicHoliday>>().add(
      PublicHoliday(id: newId(), date: _date, name: _name.text.trim()),
    );
    PeopleDesk.of(
      context,
    ).log('Settings', 'Added the holiday ${_name.text.trim()}');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add a holiday', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        DateField(
          label: 'Date',
          value: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
        FilledButton(onPressed: _save, child: const Text('Save holiday')),
      ],
    ),
  );
}
