import 'package:stayza/core/core.dart';

import 'data/mappers.dart';
import 'domain/booking.dart';
import 'domain/conversation.dart';
import 'domain/listing.dart';
import 'domain/review.dart';
import 'domain/wishlist.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/messages_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/pages/wishlists_page.dart';
import 'presentation/widgets/intro_art.dart';

class StayzaApp extends StatelessWidget {
  const StayzaApp({super.key, required this.services});

  final AppServices services;

  static int _unread(BuildContext context) => context
      .watch<CollectionCubit<Conversation>>()
      .items
      .where((c) => c.unread > 0)
      .length;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Stayza',
    brand: const Brand(
      color: Color(0xFFE11D48),
      font: BrandFont.outfit,
      radius: 18,
      lightBackground: Colors.white,
    ),
    requiresAccount: true,
    authArtwork: const DoorstepArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.key_rounded,
        title: 'Arrive like you live there',
        body:
            'Address, door code and host in one place, ready two days before '
            'you turn the key.',
        artwork: ArrivalArtwork(),
      ),
      IntroSlide(
        icon: Icons.cottage_rounded,
        title: 'Homes with a story',
        body:
            'Cabins, lofts, riads and one houseboat. See the full price and '
            'the refund terms before you book.',
        artwork: VarietyArtwork(),
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Listing>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Listing>(listingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Booking>(bookingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit<Review>(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Wishlist>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Wishlist>(wishlistRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Conversation>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Conversation>(conversationRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Explore',
          icon: Icons.search_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Wishlists',
          icon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
          page: WishlistsPage(),
        ),
        ShellTab(
          label: 'Trips',
          icon: Icons.key_outlined,
          selectedIcon: Icons.key,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Messages',
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          badge: _unread,
          page: MessagesPage(),
        ),
      ],
    ),
  );
}
