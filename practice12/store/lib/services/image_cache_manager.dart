import 'package:material_ui/material_ui.dart';

import '../gen/assets.gen.dart';

class ImageCacheManager {
  const ImageCacheManager._();

  static const int galleryCacheHeight = 150;

  static final List<AssetGenImage> _galleryImages = [
    Assets.images.gallery.photo01,
    Assets.images.gallery.photo02,
    Assets.images.gallery.photo03,
    Assets.images.gallery.photo04,
    Assets.images.gallery.photo05,
    Assets.images.gallery.photo06,
    Assets.images.gallery.photo07,
    Assets.images.gallery.photo08,
    Assets.images.gallery.photo09,
    Assets.images.gallery.photo10,
  ];

  static Future<void> precacheAll(BuildContext context) async {
    await Future.wait([
      precacheImage(
        Assets.images.promo.provider(),
        context,
        onError: _logError,
      ),
      precacheImage(
        Assets.images.heavyBackground.provider(),
        context,
        onError: _logError,
      ),
      for (final asset in _galleryImages)
        precacheImage(_galleryProvider(asset), context, onError: _logError),
    ]);
  }

  static void clear() {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }

  static ImageProvider _galleryProvider(AssetGenImage asset) =>
      ResizeImage.resizeIfNeeded(null, galleryCacheHeight, asset.provider());

  static void _logError(Object error, StackTrace? stackTrace) {
    debugPrint('Ошибка предзагрузки изображения: $error');
  }
}
