import 'package:api_client/api_client.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core_utils/core_utils.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myapp/cubit/theme_cubit.dart';
import 'package:myapp/di/injection.dart';
import 'package:myapp/gen/assets.gen.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/camera_service.dart';
import 'package:myapp/services/clock_service.dart';
import 'package:myapp/services/location_service.dart';
import 'package:myapp/services/post_api.dart';
import 'package:myapp/services/storage_service.dart';
import 'package:my_math/my_math.dart';
import 'package:ui_kit/ui_kit.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _locationService = LocationService();
  final _authService = AuthService();
  final _cameraService = CameraService();
  final _storageService = StorageService();
  final _apiClient = ApiClient(baseUrl: 'https://jsonplaceholder.typicode.com');
  final _dio = Dio();
  late final _postApi = PostApi(_dio);
  final _clockService = getIt<ClockService>();
  String _status = 'Готово';

  @override
  void dispose() {
    _apiClient.close();
    _dio.close();
    super.dispose();
  }

  Future<void> _readLocation() async {
    try {
      final position = await _locationService.currentPosition();
      if (mounted) {
        setState(() {
          _status = position == null
              ? 'Местоположение недоступно'
              : '${position.latitude}, ${position.longitude}';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = 'Не удалось получить местоположение');
      }
    }
  }

  Future<void> _authenticate() async {
    final authenticated = await _authService.authenticate();
    if (mounted) {
      setState(() {
        _status = authenticated ? 'Проверка пройдена' : 'Проверка отменена';
      });
    }
  }

  Future<void> _checkStorage() async {
    try {
      final path = await _storageService.documentsPath();
      if (mounted) {
        setState(() => _status = 'Хранилище: $path');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = 'Путь к хранилищу недоступен');
      }
    }
  }

  Future<void> _checkApi() async {
    try {
      final result = await _apiClient.getJson('/posts/1');
      final post = await _postApi.getPost(1) as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          _status = 'API: ${result['id']} / ${post['id']}';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = 'Сетевой запрос не выполнен');
      }
    }
  }

  Future<void> _checkCameras() async {
    try {
      final count = await _cameraService.availableCameraCount();
      if (mounted) {
        setState(() => _status = 'Доступно камер: $count');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = 'Камера недоступна');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyApp'),
        actions: [
          IconButton(
            onPressed: context.read<ThemeCubit>().toggle,
            icon: Icon(
              context.watch<ThemeCubit>().state
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: 'Сменить тему',
          ),
          IconButton(
            onPressed: () => showLicensePage(context: context),
            icon: const Icon(Icons.info_outline),
            tooltip: 'Лицензии',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Image.asset(Assets.images.universityMark.path, height: 64),
          ),
          const SizedBox(height: 12),
          InfoCard(
            title: 'Управление зависимостями',
            subtitle: 'Локальные пакеты и плагины · ${formatAmount(add(1, 2))}',
          ),
          const SizedBox(height: 8),
          Text('Дата: ${_clockService.now().toLocal()}'),
          const SizedBox(height: 16),
          Text(_status, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _readLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Получить местоположение'),
          ),
          FilledButton.icon(
            onPressed: _authenticate,
            icon: const Icon(Icons.fingerprint),
            label: const Text('Биометрическая проверка'),
          ),
          FilledButton.icon(
            onPressed: _checkStorage,
            icon: const Icon(Icons.folder),
            label: const Text('Проверить хранилище'),
          ),
          FilledButton.icon(
            onPressed: _checkApi,
            icon: const Icon(Icons.cloud),
            label: const Text('Проверить API'),
          ),
          FilledButton.icon(
            onPressed: _checkCameras,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Проверить камеры'),
          ),
          OutlinedButton.icon(
            onPressed: () => context.router.pushPath('/map'),
            icon: const Icon(Icons.map),
            label: const Text('Открыть карту'),
          ),
        ],
      ),
    );
  }
}
