import 'package:smart_home_app/data/remote/dto/firestore_codec.dart';
import 'package:smart_home_app/domain/entities/device.dart';

// DTO пристрою: відокремлює формат сервера та кешу від доменної сутності.
class DeviceDto {
  const DeviceDto({
    required this.id,
    required this.name,
    required this.room,
    required this.type,
    required this.isOn,
  });

  factory DeviceDto.fromEntity(Device device) => DeviceDto(
    id: device.id,
    name: device.name,
    room: device.room,
    type: device.type.name,
    isOn: device.isOn,
  );

  // Документ Firestore: id береться з поля "name" документа.
  factory DeviceDto.fromFirestore(Map<String, Object?> document) =>
      DeviceDto.fromJson({
        ...FirestoreCodec.decodeFields(document),
        'id': FirestoreCodec.documentId(document),
      });

  // Звичайний JSON — формат локального кешу.
  factory DeviceDto.fromJson(Map<String, Object?> json) => DeviceDto(
    id: json['id']! as String,
    name: json['name']! as String,
    room: json['room']! as String,
    type: json['type']! as String,
    isOn: json['isOn']! as bool,
  );

  final String id;
  final String name;
  final String room;
  final String type;
  final bool isOn;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'room': room,
    'type': type,
    'isOn': isOn,
  };

  // Без id: у Firestore він є частиною шляху документа.
  Map<String, Object?> toFirestore() => FirestoreCodec.encodeFields({
    'name': name,
    'room': room,
    'type': type,
    'isOn': isOn,
  });

  Device toEntity() => Device(
    id: id,
    name: name,
    room: room,
    // Невідомий тип з сервера не ламає застосунок.
    type: DeviceType.values.asNameMap()[type] ?? DeviceType.sensor,
    isOn: isOn,
  );
}
