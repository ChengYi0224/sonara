import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/domain/entities/chat_reply.dart';
import 'package:sonara/domain/repositories/i_chat_repository.dart';
import 'package:sonara/presentation/providers/chat_provider.dart';

class _Repo implements IChatRepository {
  final calls = <({int? contactId, bool aboutSelf})>[];

  @override
  Future<ChatReply> send(String message, {int? contactId, bool aboutSelf = false}) async {
    calls.add((contactId: contactId, aboutSelf: aboutSelf));
    return const ChatReply(reply: '好');
  }
}

void main() {
  test('選了只聊我自己，送出時帶 aboutSelf，切回自動後不帶', () async {
    final repo = _Repo();
    final notifier = ChatNotifier(repo);

    notifier.selectSelf();
    await notifier.send('晚餐吃什麼');
    expect(repo.calls.last, (contactId: null, aboutSelf: true));
    expect(notifier.state.bubbles, hasLength(2));

    notifier.selectContact(null);
    expect(notifier.state.aboutSelf, isFalse);
    expect(notifier.state.bubbles, isEmpty);
    await notifier.send('他最近好嗎');
    expect(repo.calls.last, (contactId: null, aboutSelf: false));
  });
}
