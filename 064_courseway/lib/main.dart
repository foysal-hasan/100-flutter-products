import 'package:courseway/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'courseway',
    seed: mockSeed,
  );
  runApp(CoursewayApp(services: services));
}
