import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/chapter_one/data/chapter_one_repository.dart';
import '../../features/posts/posts.dart';
import '../di/injector_module.dart';

class RepositoriesHolder extends StatelessWidget {
  const RepositoriesHolder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PostsRepository>(
          create: (context) =>
              PostsRepositoryImpl(postsApiService: InjectorModule.locator()),
        ),
        RepositoryProvider<ChapterOneRepository>(
          create: (context) => HiveChapterOneRepository(
            Hive.box<Object?>(HiveChapterOneRepository.boxName),
          ),
        ),
      ],
      child: child,
    );
  }
}
