import 'package:newswire/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'newswire',
    seed: mockSeed,
  );
  runApp(NewswireApp(services: services));
}
