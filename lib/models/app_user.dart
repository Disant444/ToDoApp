/// Modelo de usuario propio de la app, independiente de `firebase_auth`.
/// Permite que la UI funcione igual en modo local (sin Firebase) y en
/// modo real (con Firebase conectado).
class AppUser {
  final String uid;
  final String email;
  final String? displayName;

  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
  });

  AppUser copyWith({String? displayName}) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
    );
  }
}
