import 'package:flutter/material.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/user_avatar.dart';

// AppBar головного екрана: привітання та аватар для переходу в профіль.
class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DashboardAppBar({
    required this.user,
    required this.onProfileTap,
    super.key,
  });

  final User? user;
  final VoidCallback onProfileTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final current = user;
    return AppBar(
      title: Text(
        current == null ? 'Smart Home' : 'Привіт, ${current.firstName}!',
      ),
      actions: [
        if (current != null)
          IconButton(
            tooltip: 'Профіль',
            onPressed: onProfileTap,
            icon: UserAvatar(initials: current.initials, radius: 18),
          ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}
