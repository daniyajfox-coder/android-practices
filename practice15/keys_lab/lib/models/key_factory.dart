import 'package:flutter/widgets.dart';

class EntityKey<T> extends ValueKey<(Type, String)> {
  EntityKey(String id) : super((T, id));
}

class KeyFactory {
  const KeyFactory._();

  static EntityKey<T> forEntity<T>(String id) => EntityKey<T>(id);
}
