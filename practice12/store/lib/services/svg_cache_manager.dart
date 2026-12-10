import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgCacheManager {
  const SvgCacheManager._();

  static Future<void> precache(BuildContext context, String assetPath) async {
    await SvgAssetLoader(assetPath).loadBytes(context);
  }
}
