import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

@RoutePage()
class MapPage extends StatelessWidget {
  const MapPage({super.key});

  static const bool _mapsEnabled = bool.fromEnvironment('GOOGLE_MAPS_ENABLED');
  static const _initialPosition = CameraPosition(
    target: LatLng(55.751244, 37.618423),
    zoom: 11,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карта')),
      body: _mapsEnabled
          ? const GoogleMap(
              initialCameraPosition: _initialPosition,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
            )
          : const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Для карты задайте GOOGLE_MAPS_API_KEY и включите '
                  'сборку с GOOGLE_MAPS_ENABLED=true.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
    );
  }
}
