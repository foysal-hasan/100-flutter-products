import 'package:radiogarden/core/core.dart';

import 'data/mappers.dart';
import 'domain/airwaves.dart';
import 'presentation/cubits/radio_prefs.dart';
import 'presentation/cubits/tuner_cubit.dart';
import 'presentation/pages/radio_home.dart';
import 'presentation/widgets/intro_art.dart';

class RadiogardenApp extends StatelessWidget {
  const RadiogardenApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'RadioDial',
    brand: const Brand(
      color: Color(0xFF0277B0),
      accent: Color(0xFFF97316),
      font: BrandFont.spaceGrotesk,
      radius: 24,
      darkBackground: Color(0xFF07131B),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Station>(
        '/stations',
        StationMapper.fromJson,
        StationMapper.toJson,
      ),
      _collection<City>('/cities', CityMapper.fromJson, CityMapper.toJson),
      _collection<Program>(
        '/programs',
        ProgramMapper.fromJson,
        ProgramMapper.toJson,
      ),
      _collection<Track>('/tracks', TrackMapper.fromJson, TrackMapper.toJson),
      _collection<Follow>(
        '/follows',
        FollowMapper.fromJson,
        FollowMapper.toJson,
      ),
      _collection<SavedSong>('/songs', SongMapper.fromJson, SongMapper.toJson),
      _collection<Recording>(
        '/recordings',
        RecordingMapper.fromJson,
        RecordingMapper.toJson,
      ),
      _collection<Session>(
        '/sessions',
        SessionMapper.fromJson,
        SessionMapper.toJson,
      ),
      _collection<Alarm>('/alarms', AlarmMapper.fromJson, AlarmMapper.toJson),
      BlocProvider<RadioPrefsCubit>(create: (_) => RadioPrefsCubit(services)),
      BlocProvider<TunerCubit>(
        create: (context) => TunerCubit(
          frequency: context.read<RadioPrefsCubit>().state.lastFrequency,
          onSession: context.read<CollectionCubit<Session>>().add,
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.radio_rounded,
        title: 'A dial for the whole world',
        body:
            'Turn past the static and land in Lisbon, Lagos or Oslo. No '
            'account, no algorithm.',
        artwork: DialArt(),
      ),
      IntroSlide(
        icon: Icons.fiber_manual_record_rounded,
        title: 'Never miss the late show',
        body:
            'Follow programmes, record an episode and keep the songs you heard '
            'on the way.',
        artwork: MapArt(),
      ),
      IntroSlide(
        icon: Icons.bedtime_rounded,
        title: 'Good night, good morning',
        body: 'Fall asleep to slow radio and wake up to a station you like.',
        artwork: BedsideArt(),
      ),
    ],
    home: const RadioHome(),
  );
}
