import 'package:clinicly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'clinicly',
    seed: mockSeed,
  );
  runApp(CliniclyApp(services: services));
}
