import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/connections/connection_detail_page.dart';
import '../features/connections/connection_form_page.dart';
import '../features/home/home_page.dart';
import '../features/messages/messages_page.dart';
import '../features/settings/settings_page.dart';

abstract final class Routes {
  static const home = '/';
  static const settings = '/settings';
  static const newConnection = '/connections/new';
  static String connection(int id) => '/connections/$id';
  static String editConnection(int id) => '/connections/$id/edit';
  static String messages(int id) => '/connections/$id/messages';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: Routes.home, builder: (context, state) => const HomePage()),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: Routes.newConnection,
        builder: (context, state) => const ConnectionFormPage(),
      ),
      GoRoute(
        path: '/connections/:id',
        builder: (context, state) => ConnectionDetailPage(
          connectionId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/connections/:id/messages',
        builder: (context, state) => MessagesPage(
          connectionId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/connections/:id/edit',
        builder: (context, state) => ConnectionFormPage(
          connectionId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
