class AuthUser {
  final String uid;
  final String? email;
  final bool isGuest;

  const AuthUser({
    required this.uid,
    this.email,
    required this.isGuest,
  });
}
