import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/phone_login_screen.dart';
import '../../features/auth/presentation/profile_setup_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/friends/presentation/friends_screen.dart';
import '../../features/games/presentation/games_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/messages/presentation/messages_screen.dart';
import '../../features/moments/presentation/moments_screen.dart';
import '../../features/profile/presentation/profile_detail_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/room/domain/voice_room_models.dart';
import '../../features/room/presentation/voice_room_list_screen.dart';
import '../../features/room/presentation/voice_room_screen.dart';
import '../../features/social/presentation/invite_friends_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/store/presentation/badges_and_vehicles_screen.dart';
import '../../features/store/presentation/my_items_screen.dart';
import '../../features/wallet/presentation/diamond_store_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../widgets/main_shell.dart';

/// Centralized route paths for Fun Star.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String emailLogin = '/login/email';
  static const String phoneLogin = '/login/phone';
  static const String setup = '/setup';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String games = '/games';
  static const String moments = '/moments';
  static const String messages = '/messages';
  static const String profile = '/profile';
  static const String profileDetail = '/profile/detail';
  static const String wallet = '/wallet';
  static const String diamondStore = '/wallet/diamonds';
  static const String store = '/store';
  static const String myItems = '/my-items';
  static const String rooms = '/rooms';
  static const String friends = '/friends';
  static const String inviteFriends = '/invite';
  static const String roomDetail = '/room/:roomId';
}

/// Application router provider wiring all 5 footer tabs and standalone flows.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailLogin,
        name: 'emailLogin',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.phoneLogin,
        name: 'phoneLogin',
        builder: (context, state) => const PhoneLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.setup,
        name: 'setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.games,
                name: 'games',
                builder: (context, state) => const GamesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.moments,
                name: 'moments',
                builder: (context, state) => const MomentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                name: 'messages',
                builder: (context, state) => const MessagesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profileDetail,
        name: 'profileDetail',
        builder: (context, state) => const ProfileDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallet,
        name: 'wallet',
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.diamondStore,
        name: 'diamondStore',
        builder: (context, state) => const DiamondStoreScreen(),
      ),
      GoRoute(
        path: AppRoutes.store,
        name: 'store',
        builder: (context, state) => const BadgesAndVehiclesScreen(),
      ),
      GoRoute(
        path: AppRoutes.myItems,
        name: 'myItems',
        builder: (context, state) => const MyItemsScreen(),
      ),
      GoRoute(
        path: AppRoutes.rooms,
        name: 'rooms',
        builder: (context, state) => const VoiceRoomListScreen(),
      ),
      GoRoute(
        path: AppRoutes.friends,
        name: 'friends',
        builder: (context, state) => const FriendsScreen(),
      ),
      GoRoute(
        path: AppRoutes.inviteFriends,
        name: 'inviteFriends',
        builder: (context, state) => const InviteFriendsScreen(),
      ),
      GoRoute(
        path: AppRoutes.roomDetail,
        name: 'room',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId'] ?? 'room-101';
          final room = state.extra is VoiceRoomItem
              ? state.extra! as VoiceRoomItem
              : null;
          return VoiceRoomScreen(roomId: roomId, room: room);
        },
      ),
    ],
  );
});
