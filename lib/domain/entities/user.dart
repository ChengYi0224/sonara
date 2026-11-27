class User {
  final int id;
  final String username;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.createdAt,
  });

  String get preferredName =>
      displayName?.isNotEmpty == true ? displayName! : username;
}
