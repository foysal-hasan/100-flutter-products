import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/costs.dart';
import '../../domain/workshop.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.id});

  final String id;

  void _update(BuildContext context, WorkOrder next, String text) {
    context.read<CollectionCubit<WorkOrder>>().update(next);
    context.audit(text, vehicleId: next.vehicleId);
  }

  Future<void> _schedule(BuildContext context, WorkOrder o) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: o.dueOn == null || o.dueOn!.isBefore(now) ? now : o.dueOn!,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (date == null || !context.mounted) return;
    _update(
      context,
      o.copyWith(
        dueOn: date,
        status: o.status == OrderStatus.open ? OrderStatus.scheduled : null,
      ),
      'scheduled order ${o.id} for ${Fmt.dayMonth(date)}',
    );
  }

  Future<void> _addLine(BuildContext context, WorkOrder o) async {
    final line = await context.sheet<CostLine>((_) => const _LineForm());
    if (line == null || !context.mounted) return;
    _update(
      context,
      o.withLines([...o.lines, line]),
      'added ${money(line.cents)} to order ${o.id}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final o = fleet.order(id);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.build_outlined,
          title: 'Order not found',
        ),
      );
    }
    final vehicle = fleet.vehicle(o.vehicleId);
    final canRepair = fleet.can(Permission.repair) && o.isOpen;
    final waiting = o.needsApproval(fleet.prefs.approvalCents);
    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${o.id}'),
        actions: [
          if (canRepair)
            IconButton(
              tooltip: 'Schedule',
              onPressed: () => _schedule(context, o),
              icon: const Icon(Icons.edit_calendar_outlined),
            ),
        ],
      ),
      bottomNavigationBar: !canRepair
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: o.status == OrderStatus.working
                    ? FilledButton(
                        onPressed: waiting || vehicle == null
                            ? null
                            : () => context.closeOrder(o, vehicle),
                        child: Text(
                          waiting ? 'Waiting for approval' : 'Finish order',
                        ),
                      )
                    : FilledButton(
                        onPressed: waiting
                            ? null
                            : () => _update(
                                context,
                                o.copyWith(status: OrderStatus.working),
                                'started work on order ${o.id}',
                              ),
                        child: Text(
                          waiting ? 'Waiting for approval' : 'Start work',
                        ),
                      ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(o.status.label, color: context.tone(o.status.color)),
              if (o.isService) const Pill('Service'),
              if (o.grounds && o.isOpen)
                Pill('Off the road', color: context.colors.error),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Text(o.title, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            [
              'Opened ${Fmt.date(o.createdAt)}',
              if (o.doneAt != null)
                'done ${Fmt.date(o.doneAt!)}'
              else if (o.dueOn != null)
                'planned ${Fmt.date(o.dueOn!)}',
            ].join(' · '),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (o.note.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            Text(o.note, style: context.text.bodyLarge),
          ],
          const SizedBox(height: Gap.lg),
          if (vehicle != null) Card(child: VehicleRow(vehicle)),
          const SectionHeader('Costs'),
          AppCard(
            child: Column(
              children: [
                if (o.lines.isEmpty) const Text('No parts or labour yet.'),
                for (final (i, l) in o.lines.indexed)
                  Row(
                    children: [
                      Expanded(child: InfoRow(l.label, money(l.cents))),
                      if (canRepair)
                        IconButton(
                          tooltip: 'Remove ${l.label}',
                          onPressed: () => _update(
                            context,
                            o.withLines([...o.lines]..removeAt(i)),
                            'removed ${l.label} from order ${o.id}',
                          ),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                    ],
                  ),
                const Divider(height: 18),
                InfoRow('Total', money(o.total), strong: true),
                if (canRepair)
                  OutlinedButton.icon(
                    onPressed: () => _addLine(context, o),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Part or labour'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          if (waiting)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Gap.md,
                children: [
                  Text(
                    'Orders above ${money(fleet.prefs.approvalCents)} need a '
                    'fleet manager.',
                  ),
                  FilledButton(
                    onPressed: fleet.can(Permission.approveCosts)
                        ? () => _update(
                            context,
                            o.copyWith(approvedBy: fleet.myName),
                            'approved order ${o.id} for ${money(o.total)}',
                          )
                        : null,
                    child: Text('Approve ${money(o.total)}'),
                  ),
                ],
              ),
            )
          else if (o.approvedBy.isNotEmpty)
            Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: context.tone(const Color(0xFF16A34A)),
                ),
                Text('Approved by ${o.approvedBy}'),
              ],
            ),
        ],
      ),
    );
  }
}

class _LineForm extends StatefulWidget {
  const _LineForm();

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  final _form = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _cost = TextEditingController();
  bool _labour = false;

  @override
  void dispose() {
    _label.dispose();
    _cost.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      CostLine(
        _label.text.trim(),
        (double.parse(_cost.text.trim().replaceAll(',', '')) * 100).round(),
        isLabour: _labour,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Add a cost', style: context.text.titleLarge),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Part')),
            ButtonSegment(value: true, label: Text('Labour')),
          ],
          selected: {_labour},
          onSelectionChanged: (v) => setState(() => _labour = v.first),
        ),
        TextFormField(
          controller: _label,
          validator: Validators.required,
          decoration: InputDecoration(
            labelText: _labour ? 'Work done' : 'Part',
          ),
        ),
        TextFormField(
          controller: _cost,
          validator: Validators.number(min: 0.01, max: 100000),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Cost',
            prefixText: r'$ ',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Add')),
      ],
    ),
  );
}
