import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';
import 'package:smart_home_app/ui/widgets/async_error_view.dart';
import 'package:smart_home_app/ui/widgets/confirm_dialog.dart';
import 'package:smart_home_app/ui/widgets/edit_profile_sheet.dart';
import 'package:smart_home_app/ui/widgets/primary_button.dart';
import 'package:smart_home_app/ui/widgets/profile_details.dart';
import 'package:smart_home_app/ui/widgets/profile_header.dart';
import 'package:smart_home_app/ui/widgets/responsive_center.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({required this.authRepository, super.key});

  final IAuthRepository authRepository;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  static const double _wideBreakpoint = 720;

  // Профіль з сервера (або з кешу, якщо немає інтернету).
  late Future<User?> _future = widget.authRepository.getCurrentUser();
  bool _isSaving = false;

  void _reload() => setState(() {
    _future = widget.authRepository.getCurrentUser();
  });

  Future<void> _editProfile(User user) async {
    final draft = await showEditProfileSheet(context, user);
    if (draft == null || !mounted) return;
    setState(() => _isSaving = true);
    try {
      final updated = await widget.authRepository.updateProfile(draft);
      if (!mounted) return;
      setState(() {
        _future = Future.value(updated);
      });
      showAppSnackBar(context, 'Профіль оновлено');
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Щоб знову керувати домом, потрібно буде увійти ще раз.',
      confirmLabel: 'Вийти',
    );
    if (!confirmed) return;
    await widget.authRepository.logout();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: SafeArea(
        child: FutureBuilder<User?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = snapshot.data;
            if (user == null) {
              return AsyncErrorView(error: snapshot.error, onRetry: _reload);
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ResponsiveCenter(
                child: LayoutBuilder(
                  builder: (context, constraints) => _buildLayout(
                    user,
                    isWide: constraints.maxWidth >= _wideBreakpoint,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLayout(User user, {required bool isWide}) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileHeader(user: user),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Редагувати профіль',
          icon: Icons.edit_outlined,
          isLoading: _isSaving,
          onPressed: () => _editProfile(user),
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
          onPressed: _logout,
        ),
      ],
    );

    if (!isWide) {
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
  }
}
