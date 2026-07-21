import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/discover/presentation/discover_page.dart';
import '../features/catalog/presentation/search_results_page.dart';
import '../features/catalog/presentation/collection_page.dart';
import '../features/catalog/presentation/spotify_artist_page.dart';
import '../features/catalog/presentation/spotify_track_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/library/presentation/library_page.dart';
import '../features/navigation/main_shell.dart';
import '../features/playlist/presentation/local_playlist_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/settings/presentation/audio_quality_page.dart';
import '../features/settings/presentation/account_settings_page.dart';
import '../features/settings/presentation/sleep_timer_page.dart';
import '../features/settings/presentation/change_password_page.dart';
import '../features/settings/presentation/personal_info_page.dart';
import '../features/settings/presentation/social_links_page.dart';
import '../features/subscription/presentation/subscription_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: AppRoutes.home, builder: (_, __) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: AppRoutes.discover,
              builder: (_, __) => const DiscoverPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: AppRoutes.library, builder: (_, __) => const LibraryPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: AppRoutes.profile, builder: (_, __) => const ProfilePage()),
        ]),
      ],
    ),
    GoRoute(
        path: AppRoutes.playlist,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => LocalPlaylistPage(
            playlistId: state.pathParameters['id'] ?? 'unknown')),
    GoRoute(
        path: AppRoutes.player,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => AudiusTrackPage(
            spotifyId: state.pathParameters['songId'] ?? 'unknown')),
    GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => SearchResultsPage(
            initialQuery: state.uri.queryParameters['q'] ?? '')),
    GoRoute(
        path: '/collection',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => CollectionPage(
              title: state.uri.queryParameters['title'] ?? 'Danh sách nhạc',
              query: state.uri.queryParameters['q'] ?? 'music',
            )),
    GoRoute(
        path: '/artist/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            AudiusArtistPage(spotifyId: state.pathParameters['id'] ?? '')),
    GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AccountSettingsPage()),
    GoRoute(
        path: '/settings/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const PersonalInfoPage()),
    GoRoute(
        path: '/settings/password',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ChangePasswordPage()),
    GoRoute(
        path: '/settings/social',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SocialLinksPage()),
    GoRoute(
        path: '/subscription',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SubscriptionPage()),
    GoRoute(
        path: '/sleep-timer',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SleepTimerPage()),
    GoRoute(
        path: '/settings/audio-quality',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AudioQualityPage()),
    GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const LoginPage()),
    GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const RegisterPage()),
  ],
);

abstract final class AppRoutes {
  static const home = '/home';
  static const library = '/library';
  static const discover = '/discover';
  static const profile = '/profile';
  static const playlist = '/playlist/:id';
  static const player = '/player/:songId';

  static String playlistDetails(Object id) => '/playlist/$id';
  static String musicPlayer(Object songId) => '/player/$songId';
}
