import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/slot_picker.dart';
import 'confirm_page.dart';

/// First booking step: who and when.
class BookingPage extends StatefulWidget {
  const BookingPage({
    super.key,
    required this.service,
    this.extras = const [],
    this.artistId,
    this.day,
    this.clientId = meId,
  });

  final SalonService service;
  final List<AddOn> extras;
  final String? artistId;
  final DateTime? day;

  /// Set by the front desk when booking for someone else.
  final String clientId;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late String _artistId = _initialArtist();
  DateTime? _slot;
  Artist? _slotArtist;

  List<VisitLine> get _lines => [
    VisitLine(
      widget.service.name,
      widget.service.minutes,
      widget.service.cents,
    ),
    for (final e in widget.extras) VisitLine(e.name, e.minutes, e.cents),
  ];

  int get _minutes => _lines.fold(0, (sum, l) => sum + l.minutes);

  String _initialArtist() {
    final salon = Salon.read(context);
    final wanted =
        widget.artistId ??
        (widget.clientId == meId ? salon.prefs.preferredArtist : '');
    return salon.artistsFor(widget.service).any((a) => a.id == wanted)
        ? wanted
        : '';
  }

  void _pickArtist(String id) => setState(() {
    _artistId = id;
    _slot = null;
    _slotArtist = null;
  });

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final artists = salon.artistsFor(widget.service);
    final slot = _slot;
    final artist = _slotArtist;
    return Scaffold(
      appBar: AppBar(title: const Text('Who and when')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: slot == null || artist == null
                ? null
                : () => context.push<void>(
                    ConfirmPage(
                      service: widget.service,
                      lines: _lines,
                      artist: artist,
                      start: slot,
                      clientId: widget.clientId,
                    ),
                  ),
            child: Text(
              slot == null
                  ? 'Choose a time'
                  : 'Continue · ${Fmt.pattern('EEE d MMM', slot)}, '
                        '${Fmt.time(slot)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(widget.service.name, style: context.text.headlineSmall),
          Text(
            [
              duration(_minutes),
              for (final e in widget.extras) e.name,
            ].join(' · '),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Artist'),
          SizedBox(
            height: 104,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _ArtistChoice(
                  name: 'Anyone',
                  selected: _artistId.isEmpty,
                  onTap: () => _pickArtist(''),
                ),
                for (final a in artists)
                  _ArtistChoice(
                    name: a.name,
                    selected: _artistId == a.id,
                    onTap: () => _pickArtist(a.id),
                  ),
              ],
            ),
          ),
          const SectionHeader('Date and time'),
          SlotPicker(
            key: ValueKey(_artistId),
            artists: _artistId.isEmpty
                ? artists
                : artists.where((a) => a.id == _artistId).toList(),
            minutes: _minutes,
            selected: slot,
            initialDay: widget.day,
            waitlistService: widget.clientId == meId ? widget.service : null,
            onSelected: (start, artist) => setState(() {
              _slot = start;
              _slotArtist = artist;
            }),
          ),
          if (_artistId.isEmpty && artist != null)
            Text(
              '${artist.name} has the most room at that time.',
              style: context.text.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _ArtistChoice extends StatelessWidget {
  const _ArtistChoice({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(
      width: 84,
      child: Column(
        spacing: Gap.sm,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: selected ? context.colors.primary : Colors.transparent,
              ),
            ),
            child: name == 'Anyone'
                ? CircleAvatar(
                    radius: 29,
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.12,
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: context.colors.primary,
                    ),
                  )
                : Avatar(name, size: 58),
          ),
          Text(
            name.split(' ').first,
            maxLines: 1,
            style: context.text.labelLarge?.copyWith(
              color: selected ? context.colors.primary : null,
            ),
          ),
        ],
      ),
    ),
  );
}
