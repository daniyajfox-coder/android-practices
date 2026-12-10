import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SharedUi {
  static const String fontFamily = 'packages/shared_ui/SharedBrand';

  static Widget brandLogo({double size = 44}) {
    return SvgPicture.asset(
      'assets/brand_logo.svg',
      package: 'shared_ui',
      width: size,
      height: size,
    );
  }
}
