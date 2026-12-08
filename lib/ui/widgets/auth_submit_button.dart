import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/logic/auth/auth_form_cubit.dart';
import 'package:smart_home_app/ui/widgets/app_snack_bar.dart';
import 'package:smart_home_app/ui/widgets/primary_button.dart';

// Кнопка відправки форми входу / реєстрації. Показує індикатор,
// поки [AuthFormCubit] виконує запит, і SnackBar при помилці.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: (context, state) {
        if (state is AuthFormFailure) {
          showAppSnackBar(context, state.message, isError: true);
        }
      },
      builder: (context, state) => PrimaryButton(
        label: label,
        isLoading: state is AuthFormSubmitting,
        onPressed: onPressed,
      ),
    );
  }
}
