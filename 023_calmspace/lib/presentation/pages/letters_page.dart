import 'package:calmspace/core/core.dart';

import '../../domain/letters.dart';
import '../../domain/practice.dart';
import '../cubits/prefs_cubit.dart';
import 'course_page.dart';

class LettersPage extends StatefulWidget {
  const LettersPage({super.key});

  @override
  State<LettersPage> createState() => _LettersPageState();
}

class _LettersPageState extends State<LettersPage> {
  late final DateTime _seen =
      context.read<PrefsCubit>().state.lettersSeen ??
      daysBefore(DateTime.now(), 3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<PrefsCubit>();
      cubit.save(cubit.state.copyWith(lettersSeen: DateTime.now()));
    });
  }

  void _open(Letter letter) {
    if (letter.courseId != null) {
      context.push<void>(CoursePage(courseId: letter.courseId!));
    } else {
      context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = context.watchLetters();
    return Scaffold(
      appBar: AppBar(title: const Text('Letters')),
      body: letters.isEmpty
          ? const EmptyState(
              icon: Icons.mail_outline_rounded,
              title: 'Nothing yet',
              message: 'Weekly recaps and open lessons arrive here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final letter in letters)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    onTap: () => _open(letter),
                    leading: CircleAvatar(
                      backgroundColor: context.colors.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(switch (letter.kind) {
                        LetterKind.lesson => Icons.menu_book_outlined,
                        LetterKind.milestone => Icons.landscape_outlined,
                        LetterKind.streak => Icons.local_florist_outlined,
                        LetterKind.recap => Icons.calendar_view_week_rounded,
                      }, color: context.colors.primary),
                    ),
                    title: Text(
                      letter.title,
                      style: letter.date.isAfter(_seen)
                          ? context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            )
                          : null,
                    ),
                    subtitle: Text(letter.body),
                    trailing: Text(
                      letter.date.isSameDay(DateTime.now())
                          ? 'Today'
                          : Fmt.dayMonth(letter.date),
                      style: context.text.labelMedium,
                    ),
                  ),
              ],
            ),
    );
  }
}
