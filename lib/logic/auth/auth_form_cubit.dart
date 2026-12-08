import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/domain/services/network_service.dart';
import 'package:smart_home_app/logic/auth/auth_form_state.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';

export 'package:smart_home_app/logic/auth/auth_form_state.dart';

// Вхід і реєстрація. Перевіряє мережу, викликає репозиторій
// і передає користувача в [SessionCubit] — навігацію робить вже він.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository, this._network, this._session)
    : super(const AuthFormIdle());

  static const String offlineMessage =
      'Немає зʼєднання з інтернетом. Перевірте мережу та спробуйте ще раз.';

  final IAuthRepository _repository;
  final INetworkService _network;
  final SessionCubit _session;

  Future<void> login({required String email, required String password}) =>
      _submit(() => _repository.login(email: email, password: password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _submit(
    () => _repository.register(name: name, email: email, password: password),
  );

  Future<void> _submit(Future<User> Function() request) async {
    if (state is AuthFormSubmitting) return;
    emit(const AuthFormSubmitting());
    try {
      if (!await _network.isOnline()) {
        emit(const AuthFormFailure(offlineMessage));
        return;
      }
      final user = await request();
      emit(const AuthFormSuccess());
      _session.signedIn(user);
    } on AppException catch (e) {
      emit(AuthFormFailure(e.message));
    }
  }
}
