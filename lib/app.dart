import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/auth/register_page.dart';
import 'presentation/pages/auth/splash_page.dart';
import 'presentation/pages/chat/chat_page.dart';
import 'presentation/pages/contacts/contact_detail_page.dart';
import 'presentation/pages/contacts/contact_list_page.dart';
import 'presentation/pages/followers/followers_page.dart';
import 'presentation/pages/messages/message_list_page.dart';
import 'presentation/pages/profile/profile_page.dart';
import 'presentation/pages/profile/memory_profile_page.dart';
import 'presentation/pages/profile/bot_login_page.dart';
import 'presentation/pages/shell/home_shell.dart';
import 'presentation/providers/auth_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// 只在登入狀態真正改變時通知 GoRouter 重新 redirect，
/// 避免 isLoading 之類的狀態變動整個重建 router。
class _AuthRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen(
    authStateProvider.select((s) => (s.isInitializing, s.isAuthenticated)),
    (_, __) => refresh.ping(),
  );

  const publicPaths = {'/login', '/register'};

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final location = state.matchedLocation;

      if (auth.isInitializing) {
        return location == '/splash' ? null : '/splash';
      }
      if (!auth.isAuthenticated) {
        return publicPaths.contains(location) ? null : '/login';
      }
      if (publicPaths.contains(location) || location == '/splash') {
        return '/contacts';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell, location: state.uri.path),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/contacts',
              builder: (_, __) => const ContactListPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return ContactDetailPage(contactId: id);
                  },
                  routes: [
                    GoRoute(
                      path: 'messages',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) {
                        final id = int.parse(state.pathParameters['id']!);
                        return MessageListPage(contactId: id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/chat', builder: (_, __) => const ChatPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/followers',
              builder: (_, __) => const FollowersPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/me',
              builder: (_, __) => const ProfilePage(),
              routes: [
                GoRoute(path: 'memory', builder: (_, __) => const MemoryProfilePage()),
                GoRoute(path: 'bot-login', builder: (_, __) => const BotLoginPage()),
              ],
            ),
          ]),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class SonaraApp extends ConsumerWidget {
  const SonaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Sonara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
