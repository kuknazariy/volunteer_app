import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/config/app_log.dart';
import 'core/data/storage_repository.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/events/data/firestore_events_repository.dart';
import 'features/events/state/events_provider.dart';
import 'features/profile/state/profile_notifier.dart';
import 'features/profile/state/settings_notifier.dart';
import 'features/tasks/data/firestore_tasks_repository.dart';
import 'features/tasks/state/tasks_provider.dart';
import 'features/volunteers/data/firestore_volunteers_repository.dart';
import 'features/volunteers/state/volunteers_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Sentry перехоплює необроблені помилки Flutter і Dart
  await SentryFlutter.init(
    (options) {
      options.dsn = AppConfig.sentryDsn; // порожній DSN вимикає надсилання
      options.tracesSampleRate = 1.0;
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();
      AppLog.d('Starting ${AppConfig.appName} (storage: ${AppConfig.storage})');
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      final prefs = await SharedPreferences.getInstance();
      runApp(VolunteerApp(store: SettingsStore(prefs)));
    },
  );
}

class VolunteerApp extends StatelessWidget {
  final SettingsStore store;
  const VolunteerApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          Provider<StorageRepository>(create: (_) => createStorageRepository()),
          ChangeNotifierProvider(create: (_) => AuthNotifier(AuthRepository())),
          ChangeNotifierProvider(create: (_) => ProfileNotifier(AuthRepository())),
          ChangeNotifierProvider(create: (_) => SettingsNotifier(store)),
          ChangeNotifierProvider(create: (_) => EventsProvider(FirestoreEventsRepository(), store: store)),
          ChangeNotifierProvider(create: (_) => TasksProvider(FirestoreTasksRepository())),
          ChangeNotifierProvider(create: (_) => VolunteersProvider(FirestoreVolunteersRepository())),
        ],
        child: MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          navigatorObservers: [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)],
          home: const AuthGate(),
          // У dev-збірці в куті екрана показується позначка DEV
          builder: (context, child) => AppConfig.isDev
              ? Banner(message: 'DEV', location: BannerLocation.topEnd, color: Colors.deepOrange, child: child!)
              : child!,
        ),
      );
}
