import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import '../pages/result_page.dart';
import 'style.dart';

class RunTile extends StatelessWidget {
  const RunTile({super.key, required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => context.push<void>(ResultPage(runId: run.id)),
    leading: run.skill == null
        ? Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: skillColor(null),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(runIcon(run.kind), color: Colors.white, size: 22),
          )
        : SkillBadge(run.skill, size: 42),
    title: Text(run.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      '${run.kind.label}${run.skill == null ? '' : ' L${run.level}'}, '
      '${Fmt.percent(run.accuracy)}, ${Fmt.dayMonth(run.at)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Text(runFigure(run), style: context.text.titleMedium),
  );
}
