import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/ui/widgets/settings_group.dart';
import 'package:smart_home_app/ui/widgets/settings_tile.dart';

// Блок «Особисті дані» на екрані профілю.
class ProfileDetails extends StatelessWidget {
  const ProfileDetails({required this.user, super.key});

  final User user;

  static const String _notSet = 'Не вказано';

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      title: 'Особисті дані',
      children: [
        SettingsTile(icon: Icons.person, title: 'Імʼя', subtitle: user.name),
        SettingsTile(icon: Icons.email, title: 'Email', subtitle: user.email),
        SettingsTile(
          icon: Icons.phone,
          title: 'Телефон',
          subtitle: user.phone ?? _notSet,
        ),
        SettingsTile(
          icon: Icons.home_work,
          title: 'Адреса будинку',
          subtitle: user.address ?? _notSet,
        ),
      ],
    );
  }
}
