import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/app.dart';
import 'package:sonara/domain/entities/chat_history.dart';
import 'package:sonara/domain/entities/chat_reply.dart';
import 'package:sonara/domain/entities/contact.dart';
import 'package:sonara/domain/entities/contact_actions.dart';
import 'package:sonara/domain/entities/memory_event.dart';
import 'package:sonara/domain/entities/system_status.dart';
import 'package:sonara/domain/entities/token.dart';
import 'package:sonara/domain/entities/user.dart';
import 'package:sonara/domain/repositories/i_auth_repository.dart';
import 'package:sonara/domain/repositories/i_chat_repository.dart';
import 'package:sonara/domain/repositories/i_contact_repository.dart';
import 'package:sonara/presentation/pages/chat/chat_page.dart';
import 'package:sonara/presentation/pages/followers/followers_page.dart';
import 'package:sonara/presentation/providers/auth_provider.dart';
import 'package:sonara/presentation/providers/chat_provider.dart';
import 'package:sonara/presentation/providers/contact_provider.dart';
import 'package:sonara/presentation/providers/follower_provider.dart';

class _Auth implements IAuthRepository {
  @override
  Future<Token> login({required String username, required String password}) async =>
      const Token(accessToken: 'x', tokenType: 'bearer', expiresIn: 1);
  @override
  Future<Token> loginWithGoogle(String idToken) async =>
      const Token(accessToken: 'x', tokenType: 'bearer', expiresIn: 1);
  @override
  Future<User> register({
    required String username,
    required String password,
    String? email,
    String? displayName,
  }) async =>
      User(id: 1, username: username);
  @override
  Future<User> getMe() async => const User(id: 1, username: 'me');
  @override
  Future<SystemStatus> getStatus() async =>
      SystemStatus(status: 'ok', timestamp: DateTime(2026));
  @override
  Future<void> logout() async {}
  @override
  Future<String?> getAccessToken() async => 'x';
  @override
  Future<bool> isAuthenticated() async => true;
}

const _mia = Contact(id: 1, igAccountId: 'mia.chen', nickname: 'Mia', status: 'tracked');

class _Contacts implements IContactRepository {
  @override
  Future<List<Contact>> getContacts({String? status}) async => [_mia];
  @override
  Future<Contact> getContact(int id) async => _mia;
  @override
  Future<Contact> updateContact(int id, {String? nickname, String? relationshipNote}) async =>
      _mia;
  @override
  Future<List<MemoryEvent>> getEvents(int id) async => const [];
  @override
  Future<TrackResult> trackContact(String igAccountId, {int limit = 1000}) async =>
      const TrackResult(status: 'success', message: 'ok');
  @override
  Future<ExtractResult> extractContact(int id) async => ExtractResult(
        status: 'success',
        contactId: id,
        eventsExtracted: 0,
        summaryUpdated: false,
      );
}

class _Chat implements IChatRepository {
  @override
  Future<ChatReply> send(String message, {int? contactId, bool aboutSelf = false}) async =>
      ChatReply(reply: 'reply for $contactId', contactId: contactId);

  @override
  Future<ChatHistory> history({int? contactId, bool aboutSelf = false}) async =>
      (contactId: contactId, entries: const <ChatHistoryEntry>[]);
}

Widget _app() => ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_Auth()),
        contactRepositoryProvider.overrideWithValue(_Contacts()),
        chatRepositoryProvider.overrideWithValue(_Chat()),
        followerDemoModeProvider.overrideWith((ref) => true),
      ],
      child: const SonaraApp(),
    );

void main() {
  testWidgets('contact detail → 問 AI 閨蜜 opens chat bound to that contact',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();
    expect(find.text('關係摘要'), findsOneWidget);

    await tester.tap(find.text('問 AI 閨蜜'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('正在聊：Mia'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hi');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('reply for 1'), findsOneWidget);
  });

  testWidgets('followers tab shows unfollowers from demo data', (tester) async {
    // 拉高畫面讓懶載入的清單項目也被建出來
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.7;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('粉絲動態').last);
    await tester.pumpAndSettle();

    expect(find.byType(FollowersPage), findsOneWidget);
    expect(find.textContaining('退追 '), findsWidgets);
    expect(find.text('你仍追蹤'), findsWidgets);
  });
}
