import 'package:railmate/core/core.dart';

import '../../domain/network.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/next_trip_card.dart';
import '../widgets/plan_form.dart';
import '../widgets/route_card.dart';
import 'inbox_page.dart';
import 'results_page.dart';
import 'route_form_page.dart';
import 'settings_page.dart';
import 'station_picker_page.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  late PlanQuery _query = _initial;

  PlanQuery get _initial {
    final now = DateTime.now();
    final home = context.read<PreferencesCubit>().state.home;
    final isLate = now.hour >= 20;
    final isDaytime = now.hour >= 5 && !isLate;
    return PlanQuery(
      from: home,
      to: home == 'harbour' ? 'northgate' : 'harbour',
      date: DateTime(now.year, now.month, now.day + (isLate ? 1 : 0)),
      minutes: isDaytime ? now.hour * 60 + now.minute : 7 * 60,
    );
  }

  Future<void> _pickStation({required bool isFrom}) async {
    final id = await context.push<String>(
      StationPickerPage(title: isFrom ? 'From where?' : 'Where to?'),
    );
    if (id == null || !mounted) return;
    setState(
      () =>
          _query = isFrom ? _query.copyWith(from: id) : _query.copyWith(to: id),
    );
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final picked = await showDatePicker(
      context: context,
      initialDate: _query.date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) {
      setState(() => _query = _query.copyWith(date: picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _query.minutes ~/ 60,
        minute: _query.minutes % 60,
      ),
    );
    if (picked != null && mounted) {
      setState(
        () =>
            _query = _query.copyWith(minutes: picked.hour * 60 + picked.minute),
      );
    }
  }

  void _search() {
    if (_query.from == _query.to) {
      context.toast('Choose two different stations');
      return;
    }
    context.read<PreferencesCubit>().searched(_query.from, _query.to);
    context.push<void>(ResultsPage(query: _query));
  }

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<PreferencesCubit>().state.recent;
    final routes = context.watch<RouteCubit>().items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('RailMate'),
        actions: const [_InboxButton(), _AccountButton(), SizedBox(width: 8)],
      ),
      body: CollectionView<Station>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            PlanForm(
              query: _query,
              onFrom: () => _pickStation(isFrom: true),
              onTo: () => _pickStation(isFrom: false),
              onSwap: () => setState(
                () =>
                    _query = _query.copyWith(from: _query.to, to: _query.from),
              ),
              onDate: _pickDate,
              onTime: _pickTime,
              onChanged: (q) => setState(() => _query = q),
              onSearch: _search,
            ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    for (final route in recent)
                      if (route.split('>') case [final from, final to])
                        ActionChip(
                          avatar: const Icon(Icons.history_rounded, size: 18),
                          label: Text(
                            '${context.stationName(from)} to '
                            '${context.stationName(to)}',
                          ),
                          onPressed: () => setState(
                            () => _query = _query.copyWith(from: from, to: to),
                          ),
                        ),
                  ],
                ),
              ),
            ],
            const NextTripCard(),
            SectionHeader(
              'My routes',
              actionLabel: 'Add',
              onAction: () => context.push<void>(const RouteFormPage()),
            ),
            if (routes.isEmpty)
              const Text(
                'Save your commute to see its next trains and delays here.',
              ),
            for (final route in routes) RouteCard(route),
          ],
        ),
      ),
    );
  }
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context
        .watchNotices()
        .where((n) => !read.contains(n.id))
        .length;
    return IconButton(
      tooltip: 'Notifications',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Account and settings',
    onPressed: () => context.push<void>(const RailSettingsPage()),
    icon: Avatar(
      context.select((AccountCubit c) => c.state.user?.name ?? 'Me'),
      size: 32,
    ),
  );
}
