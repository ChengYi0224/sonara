class Token {
  final String accessToken;
  final String tokenType;
  final int expiresIn;

  const Token({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
  });
}
