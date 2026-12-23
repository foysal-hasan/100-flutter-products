import 'package:nutrilog/core/core.dart';

import '../widgets/day_view.dart';

/// One day opened from the plan, highlights or insights.
class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(Fmt.pattern('EEEE d MMMM', day))),
    body: DayView(day: day),
  );
}
