import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/logic/flashlight/flashlight_cubit.dart';
import 'package:smart_home_app/logic/profile/profile_cubit.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';
import 'package:smart_home_app/ui/widgets/async_error_view.dart';
import 'package:smart_home_app/ui/widgets/confirm_dialog.dart';
import 'package:smart_home_app/ui/widgets/edit_profile_sheet.dart';
import 'package:smart_home_app/ui/widgets/flashlight_listener.dart';
import 'package:smart_home_app/ui/widgets/profile_layout.dart';
import 'package:smart_home_app/ui/widgets/responsive_center.dart';

// Профіль: дані користувача — з [SessionCubit],
// збереження змін і вихід — через [ProfileCubit].
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: SafeArea(
        child: switch (session.state) {
          SessionFailure(:final error) => AsyncErrorView(
            error: error,
            onRetry: session.restore,
          ),
          SessionAuthenticated(:final user) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: FlashlightListener(
              child: ResponsiveCenter(child: _ProfileBody(user)),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody(this.user);

  final User user;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) => switch (state) {
        ProfileSaved() => showAppSnackBar(context, 'Профіль оновлено'),
        ProfileFailure(:final message) => showAppSnackBar(
          context,
          message,
          isError: true,
        ),
        _ => null,
      },
      builder: (context, state) => ProfileLayout(
        user: user,
        isSaving: state is ProfileSaving,
        onEdit: () => _edit(context),
        onLogout: () => _logout(context),
        // Пасхалка: довге натискання на аватар вмикає ліхтарик.
        onAvatarLongPress: context.read<FlashlightCubit>().toggle,
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final draft = await showEditProfileSheet(context, user);
    if (draft != null) await cubit.save(draft);
  }

  Future<void> _logout(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Щоб знову керувати домом, потрібно буде увійти ще раз.',
      confirmLabel: 'Вийти',
    );
    if (confirmed) await cubit.logout();
  }
}
