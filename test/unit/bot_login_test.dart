import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/data/models/bot_login_model.dart';
import 'package:sonara/data/repositories/bot_login_repository.dart';
import 'package:sonara/presentation/providers/bot_login_provider.dart';
import 'package:dio/dio.dart';
import 'package:sonara/core/network/api_client.dart';

void main() {
  test('後端在等驗證碼或卡住時要提醒，平常不用', () {
    BotLoginStatusModel parse(Map<String, dynamic> j) => BotLoginStatusModel.fromJson(j);

    final waiting = parse({'waiting': true, 'kind': 'two_factor', 'last_error': '驗證碼不對'}).toDomain();
    expect(waiting.needsAttention, isTrue);
    expect(waiting.isTwoFactor, isTrue);
    expect(waiting.lastError, '驗證碼不對');

    final blocked = parse({'waiting': false, 'blocked': '帳密錯誤'}).toDomain();
    expect(blocked.needsAttention, isTrue);

    expect(parse({'waiting': false}).toDomain().needsAttention, isFalse);
  });

  test('不是網頁版時通知開關顯示不支援', () async {
    final notifier = PushNotifier(PushRepository(apiClient: ApiClient(Dio())));
    await Future<void>.delayed(Duration.zero);
    expect(notifier.state, PushSetting.unsupported);
  });
}
