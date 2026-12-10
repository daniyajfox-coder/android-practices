import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required int id,
    required String displayName,
    required String email,
  }) = _Profile;
}

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.loading() = ProfileLoading;

  const factory ProfileState.loaded(Profile profile) = ProfileLoaded;

  const factory ProfileState.failed(String message) = ProfileFailed;
}

String describeProfileState(ProfileState state) {
  return switch (state) {
    ProfileLoading() => 'Загрузка',
    ProfileLoaded(:final profile) => profile.displayName,
    ProfileFailed(:final message) => message,
  };
}
