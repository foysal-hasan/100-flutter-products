import 'package:nestling/core/core.dart';

import '../../domain/delivery.dart';
import '../../domain/order.dart';
import '../widgets/slot_picker.dart';

/// Moves a delivery to another day or window.
class ReschedulePage extends StatefulWidget {
  const ReschedulePage({super.key, required this.order});

  final Order order;

  @override
  State<ReschedulePage> createState() => _ReschedulePageState();
}

class _ReschedulePageState extends State<ReschedulePage> {
  DateTime? _day;
  DeliveryWindow? _window;

  /// Days the slowest piece still needs in the workshop.
  int get _leadLeft {
    final lead = widget.order.lines.fold<int>(
      0,
      (most, l) => l.leadDays > most ? l.leadDays : most,
    );
    final passed = DateTime.now().difference(widget.order.placedAt).inDays;
    return (lead - passed).clamp(0, lead);
  }

  Future<void> _save(DateTime day, DeliveryWindow window) async {
    if (!widget.order.canChange(DateTime.now())) {
      context.toast('Too late to change, the van is planned');
      return;
    }
    final isSaved = await context.read<CollectionCubit<Order>>().update(
      widget.order.copyWith(deliveryDay: day, window: window),
    );
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('See you ${Fmt.weekday(day)}');
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    final window = _window;
    final deadline = widget.order.arrivesAt.subtract(Order.changeNotice);
    return Scaffold(
      appBar: AppBar(title: const Text('Change date')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'Planned for ${Fmt.weekday(widget.order.deliveryDay)}, '
            '${widget.order.window.label}. Changes are free until '
            '${Fmt.weekday(deadline)}, ${Fmt.time(deadline)}.',
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: Gap.xl),
          SlotPicker(
            leadDays: _leadLeft,
            assemblyMinutes: widget.order.level == ServiceLevel.assembly
                ? totalAssembly(widget.order.lines)
                : 0,
            day: day,
            window: window,
            onChanged: (day, window) => setState(() {
              _day = day;
              _window = window;
            }),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: day == null || window == null
              ? null
              : () => _save(day, window),
          child: Text(
            window == null
                ? 'Choose a time'
                : 'Move to ${Fmt.weekday(day!)}, ${window.label}',
          ),
        ),
      ),
    );
  }
}
