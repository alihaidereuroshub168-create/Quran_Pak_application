import 'package:go_router/go_router.dart';

import '../../features/ai/ai_chat_screen.dart';
import '../../features/bookmarks/bookmarks_screen.dart';
import '../../features/hadith/books_screen.dart';
import '../../features/home/app_shell.dart';
import '../../features/home/home_screen.dart';
import '../../features/masail/categories_screen.dart';
import '../../features/quran/surah_list_screen.dart';
import '../../features/quran/surah_reader_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';

/// App routes.
/// Bottom tabs: Home, Quran, Hadith, Masail, Search.
/// Top-level screens: Bookmarks, Settings, AI Assistant.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/quran',
              builder: (context, state) => const SurahListScreen(),
            ),
            // Dynamic route for individual surah reader
            GoRoute(
              path: '/quran/:id',
              builder: (context, state) {
                final surahId = int.tryParse(state.pathParameters['id'] ?? '1');
                final initialAyah = state.extra != null ? (state.extra as int?) : null;
                if (surahId == null) return const SurahListScreen();
                return SurahReaderScreen(surahId: surahId, initialAyah: initialAyah);
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/hadith',
              builder: (context, state) => const BooksScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/masail',
              builder: (context, state) => const CategoriesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/bookmarks',
      builder: (context, state) => const BookmarksScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/ai',
      builder: (context, state) => const AiChatScreen(),
    ),
  ],
);
