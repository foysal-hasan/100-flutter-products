import 'package:pageturner/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'pageturner',
    seed: mockSeed,
  );
  runApp(PageturnerApp(services: services));
}
