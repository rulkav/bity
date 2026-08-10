import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/features/chapter_one/chapter_one.dart';
import 'package:flutter_bloc_project_starter/features/posts/posts.dart';
import 'package:go_router/go_router.dart';

import 'screens/screens.dart';
import 'widgets/widgets.dart';

const String homeRoute = '/';
const String chapterOneRoute = '/chapter-one';
const String pagesRoute = '/pages';
const String postsRoute = '/posts';
const String pagesDynamicRoute = ':id';
const String firstPageRoute = '/pages/1';

final goRouter = GoRouter(
  initialLocation: chapterOneRoute,
  errorBuilder: (context, state) => ErrorScreen(state.error),
  routes: [
    GoRoute(
      path: chapterOneRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: BlocProvider<ChapterOneCubit>(
          create: (context) =>
              ChapterOneCubit(context.read<ChapterOneRepository>())..load(),
          child: const ChapterOneScreen(),
        ),
      ),
    ),
    GoRoute(
      path: homeRoute,
      pageBuilder: (context, state) =>
          _TransitionPage(key: state.pageKey, child: const HomeScreen()),
    ),
    GoRoute(
      path: postsRoute,
      pageBuilder: (context, state) =>
          _TransitionPage(key: state.pageKey, child: const PostsScreen()),
      routes: <RouteBase>[
        GoRoute(
          path: pagesDynamicRoute,
          pageBuilder: (context, state) =>
              _TransitionPage(key: state.pageKey, child: const PageWidget()),
        ),
      ],
    ),
    GoRoute(
      path: pagesRoute,
      pageBuilder: (context, state) =>
          _TransitionPage(key: state.pageKey, child: const PagesListScreen()),
      routes: <RouteBase>[
        GoRoute(
          path: pagesDynamicRoute,
          pageBuilder: (context, state) =>
              _TransitionPage(key: state.pageKey, child: const PageWidget()),
        ),
      ],
    ),
  ],
);

class _TransitionPage extends CustomTransitionPage {
  _TransitionPage({super.key, required super.child})
    : super(
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}
