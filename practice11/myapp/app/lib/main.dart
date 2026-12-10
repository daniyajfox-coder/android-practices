import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myapp/cubit/theme_cubit.dart';
import 'package:myapp/di/injection.dart';
import 'package:myapp/routing/app_router.dart';
import 'package:myapp/services/preferences_store.dart';
import 'package:myapp/services/push_notifications_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();

  if (const bool.fromEnvironment('FIREBASE_ENABLED') && !kIsWeb) {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushNotificationsService().requestPermission();
  }

  final settings = PreferencesStore();
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/licenses/app_license.txt');
    yield LicenseEntryWithLineBreaks(['MyApp'], text);
  });

  runApp(
    BlocProvider(create: (_) => ThemeCubit(settings), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final AppRouter _router = AppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDarkMode) {
        return MaterialApp.router(
          title: 'MyApp',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _router.config(),
        );
      },
    );
  }
}
