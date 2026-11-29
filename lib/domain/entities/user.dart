class User {
  final int id;
  final String username;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final DateTime? createdAt;

  /// 擁有者才管得到 Bot 登入。
  final bool isOwner;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.createdAt,
    this.isOwner = false,
  });

  String get preferredName =>
      displayName?.isNotEmpty == true ? displayName! : username;
}
