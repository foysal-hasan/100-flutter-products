import 'package:tablevine/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'tablevine',
    seed: mockSeed,
  );
  runApp(TableVineApp(services: services));
}
