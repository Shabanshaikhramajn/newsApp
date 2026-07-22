import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/articles/presentation/wsjscreen.dart';
import '../features/auth/data/auth_local.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/articles/presentation/home_screen.dart';
import '../features/articles/presentation/bookmarks_screen.dart';
import '../features/articles/presentation/article_detail_screen.dart';
import '../features/articles/data/models/article.dart';

GoRouter buildRouter() => GoRouter(
  initialLocation: '/home',

  redirect: (context, state) async {
    final (loggedIn, _) = await AuthLocal().status();

    final isLoginPage = state.matchedLocation == '/login';

    if (!loggedIn && !isLoginPage) {
      return '/login';
    }

    if (loggedIn && isLoginPage) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (ctx, st) => const LoginScreen(),
    ),

    GoRoute(
      path: '/home',
      builder: (ctx, st) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'detail',
          builder: (ctx, st) {
            final article = st.extra as Article?;

            if (article == null) {
              return const Scaffold(
                body: Center(
                  child: Text('Article not found'),
                ),
              );
            }

            return ArticleDetailScreen(article: article);
          },
        ),

        GoRoute(
          path: 'bookmarks',
          builder: (ctx, st) => const BookmarksScreen(),
        ),
        GoRoute(
          path: 'wsj',
          builder: (ctx, st) => const WsjScreen(),
        ),
      ],
    ),
  ],
);