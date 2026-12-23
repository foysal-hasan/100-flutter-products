import 'package:kidscount/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'kidscount',
    seed: mockSeed,
  );
  runApp(KidscountApp(services: services));
}
