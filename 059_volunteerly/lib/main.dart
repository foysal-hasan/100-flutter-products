import 'package:volunteerly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'volunteerly',
    seed: mockSeed,
  );
  runApp(VolunteerlyApp(services: services));
}
