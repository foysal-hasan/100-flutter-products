import 'package:campnest/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'campnest',
    seed: mockSeed,
  );
  runApp(CampNestApp(services: services));
}
