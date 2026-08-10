// import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_strategy/url_strategy.dart';

// import '../../firebase_options.dart';
import '../../features/chapter_one/data/chapter_one_repository.dart';
import '../di/injector_module.dart';
import '../utils/app_bloc_observer.dart';
import '../utils/utils.dart';
import 'localization_service.dart';
import 'logger.dart';
import 'theme_box.dart';

class AppBootstrapper {
  Future<void> bootstrap() async {
    await InjectorModule.inject();

    // Firebase remains behind repository interfaces until native config exists.
    await LocalizationService().initialize();
    await ThemeBox().initialize();
    await Hive.openBox<Object?>(HiveChapterOneRepository.boxName);
    await LoggerBootstrapper().setupLogger();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);

    AppBlocObserver().observe();
    setPathUrlStrategy();
  }
}
