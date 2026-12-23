import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';
import '../widgets/word_tile.dart';

/// Past words of the day, grouped by month.
class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  static const _days = 60;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    DateTime day(int back) => DateTime(now.year, now.month, now.day - back);
    return Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: CollectionView<Word>(
        builder: (context, words) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          itemCount: _days,
          itemBuilder: (context, i) {
            final date = day(i);
            final startsMonth = i == 0 || date.month != day(i - 1).month;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (startsMonth)
                  SectionHeader(
                    Fmt.pattern('MMMM y', date),
                    padding: EdgeInsets.only(top: i == 0 ? 8 : 28, bottom: 4),
                  ),
                WordTile(
                  word: wordOfTheDay(words, date),
                  kicker: i == 0 ? 'Today' : Fmt.weekday(date),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
