import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/primary_button.dart';
import 'package:smart_home_app/ui/widgets/profile_details.dart';
import 'package:smart_home_app/ui/widgets/profile_header.dart';

// Вміст профілю: на вузьких екранах — колонка, на широких — дві колонки.
class ProfileLayout extends StatelessWidget {
  const ProfileLayout({
    required this.user,
    required this.isSaving,
    required this.onEdit,
    required this.onLogout,
    super.key,
    this.onAvatarLongPress,
  });

  static const double _wideBreakpoint = 720;

  final User user;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onLogout;
  final VoidCallback? onAvatarLongPress;

  @override
  Widget build(BuildContext context) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileHeader(user: user, onAvatarLongPress: onAvatarLongPress),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Редагувати профіль',
          icon: Icons.edit_outlined,
          isLoading: isSaving,
          onPressed: onEdit,
        ),
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileDetails(user: user),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Вийти',
          icon: Icons.logout,
          isDestructive: true,
          onPressed: onLogout,
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _wideBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              summary,
              const SizedBox(height: AppSpacing.xl),
              details,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: summary),
            const SizedBox(width: AppSpacing.xl),
            Expanded(flex: 3, child: details),
          ],
        );
      },
    );
  }
}
