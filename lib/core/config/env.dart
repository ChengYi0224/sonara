import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env.development', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'http://10.0.2.2:8000')
  static final String apiBaseUrl = _Env.apiBaseUrl;
}
