import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/cubit/theme_cubit.dart';
import 'package:myapp/di/injection.dart';
import 'package:myapp/main.dart';
import 'package:myapp/models/profile.dart';
import 'package:myapp/models/user.dart';
import 'package:myapp/services/preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(configureDependencies);

  test('сохраняет прежний интерфейс настроек', () async {
    final LegacyPreferences preferences = PreferencesStore(
      backend: _MemoryPreferencesBackend(),
    );
    await preferences.setDarkModeEnabled(true);
    expect(await preferences.isDarkModeEnabled(), isTrue);
  });

  test('сериализует поля пользователя в snake_case', () {
    const user = User(
      id: 7,
      displayName: 'Ada Lovelace',
      email: 'ada@university.edu',
    );
    expect(user.toJson()['display_name'], 'Ada Lovelace');
    expect(User.fromJson(user.toJson()).email, 'ada@university.edu');
  });

  test('обновляет неизменяемый профиль и поддерживает паттерны состояния', () {
    const profile = Profile(
      id: 1,
      displayName: 'Ada Lovelace',
      email: 'ada@university.edu',
    );
    final updated = profile.copyWith(displayName: 'Grace Hopper');
    expect(updated.displayName, 'Grace Hopper');
    expect(describeProfileState(ProfileState.loaded(profile)), 'Ada Lovelace');
  });

  testWidgets('показывает экран зависимостей', (tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) =>
            ThemeCubit(PreferencesStore(backend: _MemoryPreferencesBackend())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Управление зависимостями'), findsOneWidget);
    expect(find.text('Получить местоположение'), findsOneWidget);
  });
}

class _MemoryPreferencesBackend implements PreferencesBackend {
  final Map<String, bool> _values = <String, bool>{};

  @override
  Future<bool?> getBool(String key) async => _values[key];

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }
}
