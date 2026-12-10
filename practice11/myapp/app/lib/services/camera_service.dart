import 'package:camera/camera.dart';

class CameraService {
  Future<int> availableCameraCount() async {
    final cameras = await availableCameras();
    return cameras.length;
  }
}
