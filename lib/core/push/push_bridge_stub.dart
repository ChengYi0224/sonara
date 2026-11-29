/// 不是網頁版：不支援網頁推播。
bool pushSupported() => false;

/// granted / denied / default / unsupported
String pushPermission() => 'unsupported';

/// 目前這台裝置的訂閱（PushSubscription.toJSON() 的 JSON 字串），沒有就是 null。
Future<String?> currentPushSubscription() async => null;

/// 要通知權限並訂閱。使用者拒絕或不支援時回傳 null。要在按下按鈕的當下呼叫。
Future<String?> subscribePush(String publicKey) async => null;

/// 取消訂閱，回傳被取消的 endpoint。
Future<String?> unsubscribePush() async => null;
