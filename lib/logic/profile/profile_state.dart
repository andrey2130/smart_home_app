// Стан збереження профілю.
sealed class ProfileState {
  const ProfileState();
}

class ProfileIdle extends ProfileState {
  const ProfileIdle();
}

class ProfileSaving extends ProfileState {
  const ProfileSaving();
}

class ProfileSaved extends ProfileState {
  const ProfileSaved();
}

class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;
}
