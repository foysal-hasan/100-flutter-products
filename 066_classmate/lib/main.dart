import 'package:classmate/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'classmate',
    seed: mockSeed,
  );
  runApp(ClassmateApp(services: services));
}
