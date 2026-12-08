import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/logic/session/session_state.dart';

export 'package:smart_home_app/logic/session/session_state.dart';

// Тримає поточного користувача для всього застосунку.
// Інші кубіти (вхід, профіль) повідомляють сюди про зміни,
// а UI і навігація лише реагують на новий стан.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository) : super(const SessionInitial());

  final IAuthRepository _repository;

  User? get user => switch (state) {
    SessionAuthenticated(:final user) => user,
    _ => null,
  };

  // Автологін: відновлення збереженої сесії (у т.ч. офлайн з кешу).
  Future<void> restore() async {
    emit(const SessionLoading());
    try {
      final user = await _repository.getCurrentUser();
      emit(
        user == null
            ? const SessionUnauthenticated()
            : SessionAuthenticated(user),
      );
    } on AppException catch (e) {
      emit(SessionFailure(e));
    }
  }

  void signedIn(User user) => emit(SessionAuthenticated(user));

  void profileChanged(User user) => emit(SessionAuthenticated(user));

  Future<void> logout() async {
    try {
      await _repository.logout();
    } finally {
      emit(const SessionUnauthenticated());
    }
  }
}
