import 'package:path_provider/path_provider.dart';

class StorageService {
  Future<String> documentsPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }
}
