import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myapp/services/preferences_store.dart';

class ThemeCubit extends Cubit<bool> {
  ThemeCubit(this._settings) : super(false) {
    _restore();
  }

  final PreferencesStore _settings;

  Future<void> _restore() async {
    final enabled = await _settings.isDarkModeEnabled();
    if (!isClosed) {
      emit(enabled);
    }
  }

  Future<void> toggle() async {
    final enabled = !state;
    emit(enabled);
    await _settings.setDarkModeEnabled(enabled);
  }
}
