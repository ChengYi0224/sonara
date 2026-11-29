/// Bot 登入現在需不需要擁有者處理。
class BotLoginStatus {
  /// IG 要驗證碼，正在等輸入。
  final bool waitingForCode;

  /// 是雙重驗證碼；不是的話是 IG 寄到信箱或簡訊的安全驗證碼。
  final bool isTwoFactor;

  /// 上一次輸入的驗證碼為什麼沒過。
  final String? lastError;

  /// 登入卡住、要先處理的原因，例如帳密錯誤、要到 IG App 確認。
  final String? blockedReason;

  const BotLoginStatus({
    required this.waitingForCode,
    this.isTwoFactor = false,
    this.lastError,
    this.blockedReason,
  });

  bool get needsAttention => waitingForCode || blockedReason != null;
}
