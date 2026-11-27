import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env.development', obfuscate: true)
abstract class _DevEnv {
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'http://10.0.2.2:18731')
  static final String apiBaseUrl = __DevEnv.apiBaseUrl;
}

abstract class Env {
  /// 建置時可用 `--dart-define=API_BASE_URL=...` 指定（部署網頁版時用），
  /// 沒指定就用 .env.development 的設定。
  static const _fromDefine = String.fromEnvironment('API_BASE_URL');

  static final String apiBaseUrl =
      _fromDefine.isNotEmpty ? _fromDefine : _DevEnv.apiBaseUrl;

  /// Google 登入用的 OAuth 用戶端 ID，建置時用 `--dart-define` 帶入，要和後端 .env 的同名設定一樣。
  /// 網頁版與 Android 用 Web 用戶端；iOS 原生 App 另外用 iOS 用戶端。都沒帶時不顯示 Google 登入。
  static const googleClientIdWeb = String.fromEnvironment('GOOGLE_CLIENT_ID_WEB');
  static const googleClientIdIos = String.fromEnvironment('GOOGLE_CLIENT_ID_IOS');
}
