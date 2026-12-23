import 'package:threadly/core/core.dart';

import '../cubits/notes_cubit.dart';
import '../pages/thread_page.dart';
import 'lookups.dart';

/// Bordered preview of a quoted note.
class QuoteCard extends StatelessWidget {
  const QuoteCard(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final note = context.select((NotesCubit c) => c.byId(id));
    final canSee = note != null && context.watchRules().canSee(note);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canSee ? () => context.push<void>(ThreadPage(id: id)) : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: !canSee
                ? const SizedBox(
                    width: double.infinity,
                    child: Text('This note is not available'),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          Avatar(context.nameOf(note.authorId), size: 22),
                          Flexible(
                            child: Text(
                              context.nameOf(note.authorId),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                          ),
                          Text(
                            shortAge(note.postedAt),
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                      Text(
                        note.warning.isEmpty ? note.body : note.warning,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
