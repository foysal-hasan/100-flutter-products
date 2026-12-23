import 'package:propertypro/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'propertypro',
    seed: mockSeed,
  );
  runApp(PropertyProApp(services: services));
}
