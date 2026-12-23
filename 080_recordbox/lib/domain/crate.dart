import 'listening.dart';
import 'record.dart';
import 'trade.dart';

export 'listening.dart';
export 'record.dart';
export 'trade.dart';

/// Read-only view joining every collection the screens need.
class Crate {
  Crate({
    required this.records,
    this.shelves = const [],
    this.spins = const [],
    this.loans = const [],
    this.wants = const [],
    this.listings = const [],
    this.sales = const [],
    this.styli = const [],
  });

  final List<VinylRecord> records;
  final List<Shelf> shelves;
  final List<Spin> spins;
  final List<Loan> loans;
  final List<Want> wants;
  final List<Listing> listings;
  final List<Sale> sales;
  final List<Stylus> styli;

  VinylRecord? record(String? id) =>
      records.where((r) => r.id == id).firstOrNull;

  Shelf? shelf(String? id) => shelves.where((s) => s.id == id).firstOrNull;

  Want? want(String id) => wants.where((w) => w.id == id).firstOrNull;

  int get valueCents => records.fold(0, (sum, r) => sum + r.valueCents);
  int get paidCents => records.fold(0, (sum, r) => sum + r.paidCents);

  Loan? activeLoan(String recordId) =>
      loans.where((l) => l.recordId == recordId && l.isOut).firstOrNull;

  bool isHome(String recordId) => activeLoan(recordId) == null;

  List<Loan> loansOf(String recordId) =>
      loans.where((l) => l.recordId == recordId).toList()
        ..sort((a, b) => b.lentAt.compareTo(a.lentAt));

  /// Listens of one record, newest first.
  List<Spin> spinsOf(String recordId) =>
      spins.where((s) => s.recordId == recordId).toList()
        ..sort((a, b) => b.at.compareTo(a.at));

  int spinsSinceCleaning(VinylRecord record) {
    final cleaned = record.cleanedAt;
    return spins
        .where(
          (s) =>
              s.recordId == record.id &&
              (cleaned == null || s.at.isAfter(cleaned)),
        )
        .length;
  }

  bool needsCleaning(VinylRecord record, int every) =>
      spinsSinceCleaning(record) >= every;

  int onShelf(String shelfId) =>
      records.where((r) => r.shelfId == shelfId).length;

  bool isShelfFull(Shelf shelf) => onShelf(shelf.id) >= shelf.capacity;

  /// Another copy of the same title by the same artist, ignoring case and a
  /// leading "The".
  VinylRecord? duplicateOf(String title, String artist, {String? exceptId}) {
    String key(String s) =>
        s.trim().toLowerCase().replaceFirst(RegExp('^the '), '');
    return records
        .where(
          (r) =>
              r.id != exceptId &&
              key(r.title) == key(title) &&
              key(r.artist) == key(artist),
        )
        .firstOrNull;
  }

  List<Listing> listingsFor(Want want) =>
      listings.where((l) => l.wantId == want.id).toList()..sort((a, b) {
        final aFits = a.matches(want);
        return aFits == b.matches(want)
            ? a.totalCents.compareTo(b.totalCents)
            : aFits
            ? -1
            : 1;
      });

  List<Listing> matchesFor(Want want) =>
      listingsFor(want).where((l) => l.matches(want)).toList();

  /// Stylus on the turntable now.
  Stylus? get stylus => styli.isEmpty
      ? null
      : styli.reduce((a, b) => a.fittedAt.isAfter(b.fittedAt) ? a : b);

  /// Records at home that have gone longest without a spin; never-played ones
  /// come first, oldest purchase leading.
  List<VinylRecord> get neglected {
    DateTime last(VinylRecord r) =>
        spinsOf(r.id).firstOrNull?.at ?? DateTime(1900);
    return records.where((r) => isHome(r.id)).toList()..sort((a, b) {
      final byLast = last(a).compareTo(last(b));
      return byLast != 0 ? byLast : a.acquiredAt.compareTo(b.acquiredAt);
    });
  }

  /// Collection value per genre, highest first.
  List<MapEntry<String, int>> get valueByGenre {
    final totals = <String, int>{};
    for (final r in records) {
      totals.update(
        r.genre,
        (total) => total + r.valueCents,
        ifAbsent: () => r.valueCents,
      );
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Value of the records owned at the end of each of the last [months]
  /// months, at today's prices.
  List<({DateTime month, int cents})> growth(int months, DateTime now) => [
    for (var back = months - 1; back >= 0; back--)
      (
        month: DateTime(now.year, now.month - back),
        cents: records
            .where(
              (r) => r.acquiredAt.isBefore(
                DateTime(now.year, now.month - back + 1),
              ),
            )
            .fold(0, (sum, r) => sum + r.valueCents),
      ),
  ];

  /// Spins and their count per record since [from], most played first.
  List<({VinylRecord record, int count})> topSpins(DateTime from) {
    final counts = <String, int>{};
    for (final spin in spins) {
      if (!spin.at.isBefore(from)) {
        counts.update(spin.recordId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (final MapEntry(key: id, value: count) in counts.entries)
        if (record(id) case final r?) (record: r, count: count),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  /// Inventory for an insurer or a spreadsheet.
  String get csv {
    String cell(Object value) {
      final text = '$value';
      return text.contains(RegExp('[",\n]'))
          ? '"${text.replaceAll('"', '""')}"'
          : text;
    }

    return [
      'Artist,Title,Label,Catalogue,Year,Format,Media,Sleeve,Paid,Value',
      for (final r in [
        ...records,
      ]..sort((a, b) => a.artist.compareTo(b.artist)))
        [
          r.artist,
          r.title,
          r.label,
          r.catalogue,
          r.year,
          r.format.label,
          r.media.code,
          r.sleeve.code,
          (r.paidCents / 100).toStringAsFixed(2),
          (r.valueCents / 100).toStringAsFixed(2),
        ].map(cell).join(','),
    ].join('\n');
  }
}
