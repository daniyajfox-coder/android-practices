import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../gen/assets.gen.dart';

class ResourceService {
  const ResourceService();

  Future<File> copyDatabaseIfNeeded(AssetBundle bundle) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/prepopulated.db');
    if (!await file.exists()) {
      final data = await bundle.load(Assets.db.prepopulated);
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    return file;
  }

  Future<List<File>> extractBirdArchive(AssetBundle bundle) async {
    final directory = await getApplicationDocumentsDirectory();
    final target = Directory('${directory.path}/bird_sounds');
    if (await target.exists()) {
      final existing = target
          .listSync()
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.mp3'))
          .toList(growable: false);
      if (existing.isNotEmpty) return existing;
    }
    await target.create(recursive: true);
    final data = await bundle.load(Assets.audio.birdSounds);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final files = <File>[];
    for (final entry in archive) {
      if (!entry.isFile) continue;
      final output = File('${target.path}/${entry.name.split('/').last}');
      await output.writeAsBytes(entry.content as List<int>, flush: true);
      files.add(output);
    }
    return files;
  }

  Future<int> audioAssetSize(AssetBundle bundle) async {
    final data = await bundle.load(Assets.audio.click);
    return data.lengthInBytes;
  }
}
