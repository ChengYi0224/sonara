import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/contacts/contact_detail_page.dart';
import 'presentation/pages/contacts/contact_list_page.dart';
import 'presentation/pages/messages/message_list_page.dart';
import 'presentation/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/contacts',
    redirect: (context, state) {
      final isGoingToLogin = state.matchedLocation == '/login';

      if (!authState.isAuthenticated) {
        return '/login';
      }

      if (isGoingToLogin) {
        return '/contacts';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const ContactListPage(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return ContactDetailPage(contactId: id);
            },
            routes: [
              GoRoute(
                path: 'messages',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return MessageListPage(contactId: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class SonaraApp extends ConsumerWidget {
  const SonaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Sonara Bestie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      routerConfig: router,
    );
  }
}
