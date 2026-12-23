import 'package:salonly/core/core.dart';

import '../domain/catalogue.dart';
import '../domain/notices.dart';
import '../domain/rewards.dart';
import '../domain/slots.dart';
import '../domain/visit.dart';
import 'cubits/prefs_cubit.dart';

/// All collections of the salon, joined for the pages.
///
/// Use [Salon.watch] in `build` and [Salon.read] in callbacks.
class Salon {
  Salon._(List<T> Function<T extends Entity>() items, this.prefs, this._myName)
    : services = items<SalonService>(),
      artists = items<Artist>(),
      clients = items<Client>(),
      visits = items<Visit>(),
      reviews = items<Review>(),
      blocks = items<TimeBlock>(),
      waitlist = items<WaitlistEntry>(),
      giftCards = items<GiftCard>();

  factory Salon.watch(BuildContext context) => Salon._(
    <T extends Entity>() => context.watch<CollectionCubit<T>>().items,
    context.watch<PrefsCubit>().state,
    context.watch<AccountCubit>().state.user?.name ?? 'Guest',
  );

  factory Salon.read(BuildContext context) => Salon._(
    <T extends Entity>() => context.read<CollectionCubit<T>>().items,
    context.read<PrefsCubit>().state,
    context.read<AccountCubit>().state.user?.name ?? 'Guest',
  );

  final List<SalonService> services;
  final List<Artist> artists;
  final List<Client> clients;
  final List<Visit> visits;
  final List<Review> reviews;
  final List<TimeBlock> blocks;
  final List<WaitlistEntry> waitlist;
  final List<GiftCard> giftCards;
  final SalonPrefs prefs;
  final String _myName;

  SalonService? service(String id) =>
      services.where((s) => s.id == id).firstOrNull;

  Artist? artist(String id) => artists.where((a) => a.id == id).firstOrNull;

  String artistName(String id) => artist(id)?.name ?? 'Former artist';

  Client? client(String id) {
    final client = clients.where((c) => c.id == id).firstOrNull;
    return client == null || id != meId
        ? client
        : client.copyWith(name: _myName);
  }

  String clientName(String id) => client(id)?.name ?? 'Walk-in guest';

  List<Artist> artistsFor(SalonService s) =>
      artists.where((a) => a.categories.contains(s.category)).toList();

  List<Visit> get mine => visits.where((v) => v.clientId == meId).toList();

  int get points => pointsBalance(mine);

  Tier get tier => tierFor(spentLastYear(mine, DateTime.now()));

  /// Gift cards with money left, largest balance first.
  List<GiftCard> get wallet =>
      giftCards.where((g) => g.isMine && g.balance(visits) > 0).toList()
        ..sort((a, b) => b.balance(visits).compareTo(a.balance(visits)));

  List<Review> reviewsOf(String artistId) =>
      reviews.where((r) => r.artistId == artistId).toList()
        ..sort((a, b) => b.at.compareTo(a.at));

  Review? reviewFor(String visitId) => reviews
      .where((r) => r.visitId == visitId && visitId.isNotEmpty)
      .firstOrNull;

  List<Notice> get notices {
    final now = DateTime.now();
    return guestNotices(
      mine: mine,
      reviews: reviews,
      openSpots: waitlist
          .where(
            (w) => waitlistHasSpot(
              w,
              services: services,
              artists: artists,
              visits: visits,
              blocks: blocks,
              now: now,
            ),
          )
          .toList(),
      serviceName: (id) => service(id)?.name ?? 'Your service',
      artistName: artistName,
      reminderHours: prefs.reminderHours,
      now: now,
    );
  }

  int get unseenNotices =>
      notices.where((n) => !prefs.seenNotices.contains(n.id)).length;

  /// Free starts on [day] and who would do the work.
  Map<DateTime, Artist> slots({
    required List<Artist> from,
    required DateTime day,
    required int minutes,
    String? ignoreVisitId,
  }) => anyArtistSlots(
    artists: from,
    day: day,
    minutes: minutes,
    visits: visits.where((v) => v.id != ignoreVisitId).toList(),
    blocks: blocks,
    now: DateTime.now(),
  );
}

extension SalonActions on BuildContext {
  void saveVisit(Visit next, String message, {Visit? undoTo}) {
    final cubit = read<CollectionCubit<Visit>>()..update(next);
    undoable(message, undoTo == null ? null : () => cubit.update(undoTo));
  }

  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }

  void undoable(String message, VoidCallback? undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: undo == null
                ? null
                : SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
