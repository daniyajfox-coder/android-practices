import 'package:json_annotation/json_annotation.dart';

// Файлы part входят в одну библиотеку, поэтому анализатор перепроверяет её целиком при любом изменении части.
part 'user.g.dart';

@JsonSerializable()
class User {
  const User({
    required this.id,
    required this.displayName,
    required this.email,
  });

  final int id;
  final String displayName;
  final String email;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
