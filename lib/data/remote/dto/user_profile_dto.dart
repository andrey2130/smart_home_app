import 'package:smart_home_app/data/remote/dto/firestore_codec.dart';
import 'package:smart_home_app/domain/entities/user.dart';

// DTO профілю: документ users/{email} у Firestore і запис у кеші.
class UserProfileDto {
  const UserProfileDto({
    required this.email,
    required this.name,
    this.phone,
    this.address,
  });

  factory UserProfileDto.fromEntity(User user) => UserProfileDto(
    email: user.email,
    name: user.name,
    phone: user.phone,
    address: user.address,
  );

  factory UserProfileDto.fromFirestore(Map<String, Object?> document) =>
      UserProfileDto.fromJson({
        ...FirestoreCodec.decodeFields(document),
        'email': FirestoreCodec.documentId(document),
      });

  factory UserProfileDto.fromJson(Map<String, Object?> json) => UserProfileDto(
    email: json['email']! as String,
    name: json['name']! as String,
    phone: json['phone'] as String?,
    address: json['address'] as String?,
  );

  final String email;
  final String name;
  final String? phone;
  final String? address;

  Map<String, Object?> toJson() => {
    'email': email,
    'name': name,
    'phone': phone,
    'address': address,
  };

  Map<String, Object?> toFirestore() => FirestoreCodec.encodeFields({
    'name': name,
    'phone': phone,
    'address': address,
  });

  User toEntity() =>
      User(name: name, email: email, phone: phone, address: address);
}
