import 'package:timesheet_pro/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'timesheet_pro',
    seed: mockSeed,
  );
  runApp(TimesheetProApp(services: services));
}
