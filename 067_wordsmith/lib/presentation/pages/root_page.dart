import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../book_context.dart';
import '../widgets/editorial.dart';
import '../widgets/word_tile.dart';
import 'quiz_page.dart';

class RootPage extends StatelessWidget {
  const RootPage({super.key, required this.rootId});

  final String rootId;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final root = book.root(rootId);
    if (root == null) return Scaffold(appBar: AppBar());
    final family = book.familyOf(rootId);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Kicker('${root.language} root'),
          const SizedBox(height: 4),
          Text(root.form, style: context.text.displayMedium),
          Text(
            root.meaning,
            style: context.text.headlineSmall?.copyWith(
              color: context.colors.primary,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          Text(root.note, style: context.text.bodyLarge?.copyWith(height: 1.5)),
          RuledHeader(
            family.length == 1 ? '1 word' : 'Family of ${family.length}',
          ),
          for (final w in family) WordTile(word: w),
          if (family.length > 1) ...[
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => QuizPage.start(
                context,
                pool: family,
                source: 'Root ${root.form}',
                mode: QuizMode.meaning,
              ),
              child: const Text('Quiz this family'),
            ),
          ],
        ],
      ),
    );
  }
}
