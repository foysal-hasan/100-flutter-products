import 'package:codekata/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'codekata',
    seed: mockSeed,
  );
  runApp(CodekataApp(services: services));
}
