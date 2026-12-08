import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/errors.dart';

// Глобальний стан сесії — єдине джерело правди про поточного користувача.
// Усі стани незмінні: зміна сесії — це завжди новий обʼєкт стану.
sealed class SessionState {
  const SessionState();
}

class SessionInitial extends SessionState {
  const SessionInitial();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);

  final User user;
}

class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}

class SessionFailure extends SessionState {
  const SessionFailure(this.error);

  final AppException error;
}
