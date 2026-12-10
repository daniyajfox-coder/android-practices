import 'package:flutter/widgets.dart';

class FontSettings extends ChangeNotifier {
  String _family = 'LatoBrand';

  String get family => _family;

  void setFamily(String value) {
    if (_family == value) return;
    _family = value;
    notifyListeners();
  }
}

class FontSettingsProvider extends InheritedNotifier<FontSettings> {
  const FontSettingsProvider({
    required FontSettings settings,
    required super.child,
    super.key,
  }) : super(notifier: settings);

  static FontSettings of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<FontSettingsProvider>();
    assert(provider != null, 'FontSettingsProvider не найден в дереве.');
    return provider!.notifier!;
  }
}
