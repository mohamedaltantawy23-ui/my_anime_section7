import 'package:go_router/go_router.dart';
import '../pages/favourites_page.dart';
import '../pages/home_page.dart';
import '../pages/login_page.dart';
import 'storage_service.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final loggedIn = StorageService.instance.isLoggedIn;
    final onLoginPage = state.matchedLocation == '/login';

    if (!loggedIn && !onLoginPage) {
      return '/login';
    }
    if (loggedIn && onLoginPage) {
      return '/home';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavouritesPage(),
    ),
  ],
);
