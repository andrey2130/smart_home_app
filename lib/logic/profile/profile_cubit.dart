import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home_app/domain/entities/user.dart';
import 'package:smart_home_app/domain/repositories/auth_repository.dart';
import 'package:smart_home_app/logic/profile/profile_state.dart';
import 'package:smart_home_app/logic/session/session_cubit.dart';

export 'package:smart_home_app/logic/profile/profile_state.dart';

// Редагування профілю. Оновлений користувач потрапляє в [SessionCubit],
// тож і профіль, і привітання на головному екрані оновлюються самі.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository, this._session) : super(const ProfileIdle());

  final IAuthRepository _repository;
  final SessionCubit _session;

  Future<void> save(ProfileDraft draft) async {
    if (state is ProfileSaving) return;
    emit(const ProfileSaving());
    try {
      final updated = await _repository.updateProfile(draft);
      _session.profileChanged(updated);
      emit(const ProfileSaved());
    } on AppException catch (e) {
      emit(ProfileFailure(e.message));
    }
  }

  Future<void> logout() => _session.logout();
}
