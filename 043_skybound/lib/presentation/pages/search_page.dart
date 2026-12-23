import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/draft.dart';
import '../cubits/draft_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import '../widgets/globe.dart';
import '../widgets/next_flight_card.dart';
import 'airport_page.dart';
import 'fare_calendar_page.dart';
import 'inbox_page.dart';
import 'party_sheet.dart';
import 'results_page.dart';
import '../widgets/search_card.dart';
import '../widgets/fare_ideas.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late TripQuery _query = _initial;

  TripQuery get _initial {
    final prefs = context.read<PreferencesCubit>().state;
    final now = DateTime.now();
    return TripQuery(
      from: prefs.home,
      to: prefs.home == 'LHR' ? 'JFK' : 'LHR',
      depart: DateTime(now.year, now.month, now.day + 28),
      back: DateTime(now.year, now.month, now.day + 38),
      cabin: prefs.cabin,
    );
  }

  Future<void> _pickAirport({required bool isFrom}) async {
    final code = await context.push<String>(
      AirportPage(title: isFrom ? 'From where?' : 'Where to?'),
    );
    if (code == null || !mounted) return;
    setState(
      () => _query = isFrom
          ? _query.copyWith(from: code)
          : _query.copyWith(to: code),
    );
  }

  Future<void> _pickDate({required bool isReturn}) async {
    final date = await context.push<DateTime>(
      FareCalendarPage(
        from: isReturn ? _query.to : _query.from,
        to: isReturn ? _query.from : _query.to,
        cabin: _query.cabin,
        selected: isReturn ? _query.back : _query.depart,
        earliest: isReturn ? _query.depart : null,
      ),
    );
    if (date == null || !mounted) return;
    setState(
      () => _query = isReturn
          ? _query.returning(date)
          : _query.copyWith(depart: date),
    );
  }

  Future<void> _pickParty() async {
    final query = await context.sheet<TripQuery>((_) => PartySheet(_query));
    if (query != null && mounted) setState(() => _query = query);
  }

  void _search() {
    final problem = _query.problem;
    if (problem != null) {
      context.toast(problem);
      return;
    }
    context.read<PreferencesCubit>().searched(_query.from, _query.to);
    context.read<DraftCubit>().start(_query);
    context.push<void>(const ResultsPage());
  }

  void _useRoute(String from, String to) =>
      setState(() => _query = _query.copyWith(from: from, to: to));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 280,
          child: RouteGlobe(
            from: Airport.of(_query.from),
            to: _query.from == _query.to
                ? Airport.of(_query.from == 'JFK' ? 'LHR' : 'JFK')
                : Airport.of(_query.to),
            child: const _Header(),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -28),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchCard(
                  query: _query,
                  onAirport: _pickAirport,
                  onDate: _pickDate,
                  onParty: _pickParty,
                  onSwap: () => _useRoute(_query.to, _query.from),
                  onTripType: (isRound) => setState(
                    () => _query = _query.returning(
                      isRound
                          ? _query.depart.add(const Duration(days: 7)).dateOnly
                          : null,
                    ),
                  ),
                  onSearch: _search,
                ),
                RecentRoutes(onSelected: _useRoute),
                const SizedBox(height: 16),
                const NextFlightCard(),
                FareIdeas(home: _query.from, onSelected: _useRoute),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context
        .watchNotices()
        .where((n) => !read.contains(n.id))
        .length;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Skybound',
                  style: context.text.titleLarge?.copyWith(color: Colors.white),
                ),
              ),
              IconButton(
                tooltip: 'Alerts',
                color: Colors.white,
                onPressed: () => context.push<void>(const InboxPage()),
                icon: Badge.count(
                  count: unread,
                  isLabelVisible: unread > 0,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
