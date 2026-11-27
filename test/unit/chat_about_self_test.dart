import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/domain/entities/chat_history.dart';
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

  final historyCalls = <({int? contactId, bool aboutSelf})>[];
  List<ChatHistoryEntry> saved = const [];

  int? resolvedContactId;

  @override
  Future<ChatHistory> history({int? contactId, bool aboutSelf = false}) async {
    historyCalls.add((contactId: contactId, aboutSelf: aboutSelf));
    return (contactId: resolvedContactId, entries: saved);
  }
}

void main() {
  test('選了只聊我自己，送出時帶 aboutSelf，切回自動後不帶', () async {
    final repo = _Repo();
    final notifier = ChatNotifier(repo, loadInitialHistory: false);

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

  test('切換對象時載回那個對象之前的紀錄', () async {
    final repo = _Repo()
      ..saved = const [
        ChatHistoryEntry(fromUser: true, text: '晚餐吃什麼'),
        ChatHistoryEntry(fromUser: false, text: '吃不辣的'),
      ];
    final notifier = ChatNotifier(repo, loadInitialHistory: false);

    notifier.selectSelf();
    await Future<void>.delayed(Duration.zero);

    expect(repo.historyCalls.last, (contactId: null, aboutSelf: true));
    expect(notifier.state.isLoadingHistory, isFalse);
    expect(notifier.state.bubbles.map((b) => (b.role, b.text)), [
      (ChatRole.user, '晚餐吃什麼'),
      (ChatRole.assistant, '吃不辣的'),
    ]);
  });

  test('選自動但後端沒有可聊的人時，標記成只聊自己', () async {
    final repo = _Repo();
    final notifier = ChatNotifier(repo, loadInitialHistory: false);
    await notifier.loadHistory();
    expect(notifier.state.autoIsSelf, isTrue);

    repo.resolvedContactId = 7;
    await notifier.loadHistory();
    expect(notifier.state.autoIsSelf, isFalse);
  });
}
