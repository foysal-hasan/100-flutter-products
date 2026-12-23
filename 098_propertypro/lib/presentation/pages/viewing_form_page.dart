import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../widgets/home_card.dart';

/// Requests a viewing of [home], or moves [viewing].
class ViewingFormPage extends StatefulWidget {
  const ViewingFormPage({super.key, required this.home, this.viewing});

  final Property home;
  final Viewing? viewing;

  @override
  State<ViewingFormPage> createState() => _ViewingFormPageState();
}

class _ViewingFormPageState extends State<ViewingFormPage> {
  late final List<DateTime> _days = [
    for (var i = 0; i < 14; i++)
      DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day + i,
      ),
  ];
  late DateTime _day = _days.firstWhere(
    (d) => _times(Market.read(context), d).isNotEmpty,
  );
  DateTime? _time;
  late bool _video = widget.viewing?.isVideo ?? false;

  List<DateTime> _times(Market market, DateTime day) => viewingTimes(
    day: day,
    agentId: widget.home.agentId,
    viewings: market.viewings,
    now: DateTime.now(),
    ignoreId: widget.viewing?.id,
  );

  void _save(DateTime time) {
    final now = DateTime.now();
    final cubit = context.read<CollectionCubit<Viewing>>();
    final old = widget.viewing;
    final when = '${Fmt.weekday(time)} at ${Fmt.time(time)}';
    if (old == null) {
      cubit.add(
        Viewing(
          id: newId(),
          propertyId: widget.home.id,
          agentId: widget.home.agentId,
          at: time,
          isVideo: _video,
        ).logged(now, 'You', 'asked for $when'),
      );
    } else {
      cubit.update(
        old
            .copyWith(at: time, status: ViewingStatus.requested)
            .logged(now, 'You', 'moved it to $when'),
      );
    }
    context
      ..pop<void>()
      ..toast('Request sent for $when');
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final times = _times(market, _day);
    final time = _time;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.viewing == null ? 'Book a viewing' : 'Move viewing'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: time == null ? null : () => _save(time),
            child: Text(
              time == null
                  ? 'Choose a time'
                  : 'Request ${Fmt.pattern('EEE d MMM', time)}, '
                        '${Fmt.time(time)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          HomeRow(
            widget.home,
            subtitle:
                'with ${market.agent(widget.home.agentId)?.name ?? 'the agency'}',
            onTap: () => context.pop<void>(),
          ),
          if (widget.viewing == null) ...[
            const SectionHeader('How'),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.directions_walk_rounded),
                    label: Text('In person'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.videocam_outlined),
                    label: Text('Video tour'),
                  ),
                ],
                selected: {_video},
                onSelectionChanged: (v) => setState(() => _video = v.first),
              ),
            ),
          ],
          const SectionHeader('Day'),
          ChoiceChips<DateTime>(
            values: _days,
            selected: _day,
            labelOf: (d) => Fmt.pattern('EEE d', d),
            onSelected: (d) => setState(() {
              _day = d;
              _time = null;
            }),
          ),
          const SectionHeader('Time'),
          if (times.isEmpty)
            Text(
              _day.weekday == DateTime.sunday
                  ? 'The agency is closed on Sundays.'
                  : 'No free time that day.',
            ),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final t in times)
                ChoiceChip(
                  label: Text(
                    Fmt.time(t),
                    style: TextStyle(
                      color: t == time
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: t == time,
                  onSelected: (_) => setState(() => _time = t),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'Times that clash with your other viewings, including an hour to '
            'travel, are hidden.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
