// Firestore REST API зберігає кожне поле з явним типом:
// {"fields": {"name": {"stringValue": "Лампа"},
//             "isOn": {"booleanValue": true}}}.
// Кодек перетворює такий формат у звичайну Map і навпаки.
abstract final class FirestoreCodec {
  static Map<String, Object?> decodeFields(Map<String, Object?> document) {
    final fields = document['fields'] as Map<String, Object?>? ?? const {};
    return fields.map(
      (key, value) => MapEntry(key, _decode(value! as Map<String, Object?>)),
    );
  }

  static Map<String, Object?> encodeFields(Map<String, Object?> data) => {
    'fields': data.map((key, value) => MapEntry(key, _encode(value))),
  };

  // Останній сегмент "projects/.../documents/users/a@b.ua/devices/abc" — id.
  static String documentId(Map<String, Object?> document) =>
      (document['name']! as String).split('/').last;

  static Object? _decode(Map<String, Object?> value) {
    final MapEntry(key: type, value: raw) = value.entries.single;
    return switch (type) {
      'stringValue' => raw! as String,
      'booleanValue' => raw! as bool,
      // int64 у JSON приходить рядком.
      'integerValue' => int.parse(raw! as String),
      'doubleValue' => (raw! as num).toDouble(),
      'nullValue' => null,
      _ => throw FormatException('Непідтримуваний тип Firestore: $type'),
    };
  }

  static Map<String, Object?> _encode(Object? value) => switch (value) {
    null => {'nullValue': null},
    final String v => {'stringValue': v},
    final bool v => {'booleanValue': v},
    final int v => {'integerValue': '$v'},
    final double v => {'doubleValue': v},
    _ => throw ArgumentError('Непідтримуваний тип: ${value.runtimeType}'),
  };
}
