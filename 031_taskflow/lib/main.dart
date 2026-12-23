import 'package:taskflow/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'taskflow',
    seed: mockSeed,
  );
  runApp(TaskflowApp(services: services));
}
