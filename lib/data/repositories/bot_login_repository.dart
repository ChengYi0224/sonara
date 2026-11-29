import 'dart:convert';

import '../../core/network/api_client.dart';
import '../../core/push/push_bridge.dart' as push;
import '../../domain/entities/bot_login_status.dart';
import '../models/bot_login_model.dart';

/// Bot 登入狀態、送出驗證碼、處理完重新登入。只有擁有者能用。
class BotLoginRepository {
  final ApiClient apiClient;

  const BotLoginRepository({required this.apiClient});

  Future<BotLoginStatus> getStatus() async => (await apiClient.getBotLoginStatus()).toDomain();

  /// 回傳 (是否登入成功, 後端的說明)。
  Future<(bool, String)> submitCode(String code) async {
    final r = await apiClient.submitVerificationCode(VerificationCodeRequest(code: code.trim()));
    return (r.ok, r.message);
  }

  Future<(bool, String)> retry() async {
    final r = await apiClient.retryBotLogin();
    return (r.ok, r.message);
  }
}

/// 這台裝置的網頁推播：瀏覽器訂閱，並把訂閱交給後端。
class PushRepository {
  final ApiClient apiClient;

  const PushRepository({required this.apiClient});

  bool get supported => push.pushSupported();

  bool get denied => push.pushPermission() == 'denied';

  Future<String> publicKey() async => (await apiClient.getPushPublicKey()).publicKey;

  /// 瀏覽器已經訂閱時，再交給後端一次（換帳號登入、後端清掉時補回來），回傳是否有訂閱。
  Future<bool> syncCurrent() async {
    final current = await push.currentPushSubscription();
    if (current == null) return false;
    await apiClient.addPushSubscription(jsonDecode(current) as Map<String, dynamic>);
    return true;
  }

  /// 要在按下開關的當下呼叫：iPhone 只在使用者操作的當下才肯跳出通知權限。
  Future<bool> enable(String publicKey) async {
    final sub = await push.subscribePush(publicKey);
    if (sub == null) return false;
    await apiClient.addPushSubscription(jsonDecode(sub) as Map<String, dynamic>);
    return true;
  }

  Future<void> disable() async {
    final endpoint = await push.unsubscribePush();
    if (endpoint != null) {
      await apiClient.removePushSubscription({'endpoint': endpoint});
    }
  }
}
