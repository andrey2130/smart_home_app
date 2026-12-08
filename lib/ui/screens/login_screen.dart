import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home_app/domain/validators.dart';
import 'package:smart_home_app/logic/auth/auth_form_cubit.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';
import 'package:smart_home_app/ui/theme/app_spacing.dart';
import 'package:smart_home_app/ui/widgets/app_text_field.dart';
import 'package:smart_home_app/ui/widgets/auth_footer_link.dart';
import 'package:smart_home_app/ui/widgets/auth_layout.dart';
import 'package:smart_home_app/ui/widgets/auth_submit_button.dart';

// StatefulWidget лише для TextEditingController (локальний стан UI).
// Запит на вхід виконує [AuthFormCubit], перехід — SessionCubit.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthFormCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AuthLayout(
        title: 'Smart Home',
        subtitle: 'Увійдіть, щоб керувати своїм домом',
        footer: AuthFooterLink(
          text: 'Немає акаунта?',
          actionLabel: 'Зареєструватися',
          onPressed: () => context.go(AppRoutes.registration),
        ),
        children: [
          AppTextField(
            key: const Key('loginEmail'),
            label: 'Email',
            icon: Icons.email_outlined,
            controller: _email,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('loginPassword'),
            label: 'Пароль',
            icon: Icons.lock_outline,
            controller: _password,
            validator: Validators.required,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthSubmitButton(label: 'Увійти', onPressed: _submit),
        ],
      ),
    );
  }
}
