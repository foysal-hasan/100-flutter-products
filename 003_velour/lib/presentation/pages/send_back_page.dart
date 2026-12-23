import 'package:velour/core/core.dart';

import '../widgets/house_widgets.dart';
import '../../domain/bag.dart';
import '../../domain/order.dart';
import '../house_desk.dart';
import '../widgets/product_thumb.dart';

/// Decides a trial box, or returns pieces of a purchase.
class SendBackPage extends StatefulWidget {
  const SendBackPage({super.key, required this.order});

  final Order order;

  @override
  State<SendBackPage> createState() => _SendBackPageState();
}

class _SendBackPageState extends State<SendBackPage> {
  final Set<String> _back = {};
  bool _isSending = false;

  bool get _isTrial => widget.order.kind == OrderKind.trial;

  List<BagLine> get _lines =>
      _isTrial ? widget.order.lines : widget.order.returnable(DateTime.now());

  Future<void> _submit() async {
    if (_isSending) return;
    final now = DateTime.now();
    final isOpen = _isTrial
        ? widget.order.trialPhaseAt(now) == TrialPhase.deciding
        : widget.order.returnable(now).isNotEmpty;
    if (!isOpen) {
      context.toast('The time to send pieces back has passed');
      return;
    }
    setState(() => _isSending = true);
    final isDone = await HouseDesk.of(context).sendBack(widget.order, _back);
    if (!mounted) return;
    setState(() => _isSending = false);
    if (!isDone) return;
    context
      ..pop<void>()
      ..toast(
        _back.isEmpty
            ? 'Enjoy, everything is yours'
            : 'A courier collects tomorrow',
      );
  }

  @override
  Widget build(BuildContext context) {
    final kept = widget.order.lines
        .where((l) => !_back.contains(l.id))
        .map((l) => l.id);
    final amount = widget.order.valueOf(_isTrial ? kept : _back);
    return Scaffold(
      appBar: AppBar(title: Text(_isTrial ? 'What stays?' : 'Return pieces')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            _isTrial
                ? 'Try each one with something you already own. If it only '
                      'works on the hanger, let it go.'
                : 'Unworn, with labels. We refund within two days of '
                      'collection.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          for (final line in _lines)
            _Decision(
              line,
              isBack: _back.contains(line.id),
              onChanged: (isBack) => setState(
                () => isBack ? _back.add(line.id) : _back.remove(line.id),
              ),
            ),
          const SizedBox(height: Gap.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  _isTrial ? 'You pay' : 'You get back',
                  style: context.text.titleLarge,
                ),
              ),
              Text(Fmt.money(amount), style: context.text.titleLarge),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _isSending || !_isTrial && _back.isEmpty ? null : _submit,
          child: Text(
            _isTrial
                ? _back.isEmpty
                      ? 'Keep everything'
                      : 'Keep ${_lines.length - _back.length}, send back '
                            '${_back.length}'
                : _back.isEmpty
                ? 'Choose what goes back'
                : 'Arrange collection',
          ),
        ),
      ),
    );
  }
}

class _Decision extends StatelessWidget {
  const _Decision(this.line, {required this.isBack, required this.onChanged});

  final BagLine line;
  final bool isBack;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        spacing: 14,
        children: [
          Opacity(
            opacity: isBack ? 0.4 : 1,
            child: ProductThumb(
              garmentId: line.garmentId,
              colour: line.colour,
              width: 84,
              height: 108,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: context.text.titleMedium),
                Text(
                  '${line.variant}, ${Fmt.money(line.total, decimals: 0)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: segmentStyle(
                    context,
                  ).copyWith(visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: false, label: Text('Keep')),
                    ButtonSegment(value: true, label: Text('Send back')),
                  ],
                  selected: {isBack},
                  onSelectionChanged: (values) => onChanged(values.first),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
