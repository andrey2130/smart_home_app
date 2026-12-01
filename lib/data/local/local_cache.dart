import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/data/remote/dto/device_dto.dart';
import 'package:smart_home_app/data/remote/dto/user_profile_dto.dart';

// Локальна копія останніх успішно завантажених з сервера пристроїв.
// Список кожного користувача — окремий JSON-запис.
class DeviceCache {
  const DeviceCache(this._prefs);

  final SharedPreferences _prefs;

  // null — кешу ще немає (жодного успішного запиту).
  List<DeviceDto>? read(String ownerEmail) {
    final raw = _prefs.getString(_key(ownerEmail));
    if (raw == null) return null;
    return [
      for (final item in jsonDecode(raw) as List<Object?>)
        DeviceDto.fromJson(item! as Map<String, Object?>),
    ];
  }

  Future<void> write(String ownerEmail, List<DeviceDto> devices) =>
      _prefs.setString(
        _key(ownerEmail),
        jsonEncode([for (final d in devices) d.toJson()]),
      );

  Future<void> clear(String ownerEmail) => _prefs.remove(_key(ownerEmail));

  String _key(String ownerEmail) => 'cache.devices.$ownerEmail';
}

// Кеш профілю поточного користувача (імʼя, email, телефон, адреса).
class ProfileCache {
  const ProfileCache(this._prefs);

  final SharedPreferences _prefs;

  static const String _key = 'cache.profile';

  UserProfileDto? read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    return UserProfileDto.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  Future<void> write(UserProfileDto profile) =>
      _prefs.setString(_key, jsonEncode(profile.toJson()));

  Future<void> clear() => _prefs.remove(_key);
}
