import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/domain/entities/contact.dart';
import 'package:sonara/domain/entities/contact_actions.dart';
import 'package:sonara/domain/entities/memory_event.dart';
import 'package:sonara/domain/entities/system_status.dart';
import 'package:sonara/domain/entities/message.dart';
import 'package:sonara/domain/entities/token.dart';
import 'package:sonara/domain/entities/user.dart';
import 'package:sonara/domain/repositories/i_auth_repository.dart';
import 'package:sonara/domain/repositories/i_contact_repository.dart';
import 'package:sonara/domain/repositories/i_message_repository.dart';
import 'package:sonara/domain/usecases/get_contacts.dart';
import 'package:sonara/domain/usecases/get_messages.dart';
import 'package:sonara/domain/usecases/login.dart';

class FakeAuthRepository implements IAuthRepository {
  @override
  Future<Token> login({required String username, required String password}) async {
    return const Token(
      accessToken: 'fake_jwt_token',
      tokenType: 'bearer',
      expiresIn: 3600,
    );
  }

  @override
  Future<Token> loginWithGoogle(String idToken) async => const Token(
        accessToken: 'fake_google_jwt',
        tokenType: 'bearer',
        expiresIn: 3600,
      );

  @override
  Future<User> register({
    required String username,
    required String password,
    String? email,
    String? displayName,
  }) async =>
      User(id: 1, username: username, email: email, displayName: displayName);

  @override
  Future<User> getMe() async => const User(id: 1, username: 'test_user');

  @override
  Future<SystemStatus> getStatus() async =>
      SystemStatus(status: 'ok', timestamp: DateTime(2026));

  @override
  Future<void> logout() async {}

  @override
  Future<String?> getAccessToken() async => 'fake_jwt_token';

  @override
  Future<bool> isAuthenticated() async => true;
}

class FakeContactRepository implements IContactRepository {
  final List<Contact> contacts;
  FakeContactRepository(this.contacts);

  @override
  Future<List<Contact>> getContacts({String? status}) async {
    if (status != null) {
      return contacts.where((c) => c.status == status).toList();
    }
    return contacts;
  }

  @override
  Future<Contact> getContact(int id) async {
    return contacts.firstWhere((c) => c.id == id);
  }

  @override
  Future<Contact> updateContact(
    int id, {
    String? nickname,
    String? relationshipNote,
  }) async {
    final contact = contacts.firstWhere((c) => c.id == id);
    return Contact(
      id: contact.id,
      igAccountId: contact.igAccountId,
      displayName: contact.displayName,
      nickname: nickname ?? contact.nickname,
      relationshipNote: relationshipNote ?? contact.relationshipNote,
      status: contact.status,
      summaryCard: contact.summaryCard,
      summaryUpdatedAt: contact.summaryUpdatedAt,
      lastSyncedAt: contact.lastSyncedAt,
    );
  }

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

class FakeMessageRepository implements IMessageRepository {
  final List<Message> messages;
  FakeMessageRepository(this.messages);

  @override
  Future<MessagePage> getMessages(
    int contactId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final items = messages.where((m) => m.contactId == contactId).toList();
    return MessagePage(items: items, total: items.length);
  }
}

void main() {
  group('Login UseCase Tests', () {
    test('should return Token on non-empty credentials', () async {
      final fakeRepo = FakeAuthRepository();
      final loginUseCase = Login(fakeRepo);

      final token = await loginUseCase(username: 'test_user', password: 'password123');
      expect(token.accessToken, equals('fake_jwt_token'));
      expect(token.tokenType, equals('bearer'));
    });

    test('should throw ArgumentError when username or password is empty', () async {
      final fakeRepo = FakeAuthRepository();
      final loginUseCase = Login(fakeRepo);

      expect(
        () => loginUseCase(username: '', password: 'password123'),
        throwsArgumentError,
      );
      expect(
        () => loginUseCase(username: 'test_user', password: '   '),
        throwsArgumentError,
      );
    });
  });

  group('GetContacts UseCase Tests', () {
    test('should sort contacts by lastSyncedAt descending (newest first)', () async {
      final t1 = DateTime(2026, 9, 10);
      final t2 = DateTime(2026, 9, 18);
      final list = [
        Contact(
          id: 1,
          igAccountId: 'user1',
          status: 'tracked',
          lastSyncedAt: t1,
        ),
        Contact(
          id: 2,
          igAccountId: 'user2',
          status: 'tracked',
          lastSyncedAt: t2,
        ),
        const Contact(
          id: 3,
          igAccountId: 'user3',
          status: 'untracked',
          lastSyncedAt: null,
        ),
      ];

      final fakeRepo = FakeContactRepository(list);
      final getContacts = GetContacts(fakeRepo);

      final result = await getContacts();
      expect(result.length, equals(3));
      expect(result[0].id, equals(2)); // t2 is newest
      expect(result[1].id, equals(1)); // t1 is older
      expect(result[2].id, equals(3)); // null is last
    });
  });

  group('GetMessages UseCase Tests', () {
    test('should sort messages chronologically (sentAt ascending)', () async {
      final t1 = DateTime(2026, 9, 18, 10, 0);
      final t2 = DateTime(2026, 9, 18, 10, 5);
      final t3 = DateTime(2026, 9, 18, 10, 2);

      final list = [
        Message(
          id: 1,
          contactId: 10,
          igItemId: 'item1',
          sender: 'friend',
          content: 'Hi',
          sentAt: t1,
        ),
        Message(
          id: 2,
          contactId: 10,
          igItemId: 'item2',
          sender: 'me',
          content: 'Bye',
          sentAt: t2,
        ),
        Message(
          id: 3,
          contactId: 10,
          igItemId: 'item3',
          sender: 'friend',
          content: 'How are you?',
          sentAt: t3,
        ),
      ];

      final fakeRepo = FakeMessageRepository(list);
      final getMessages = GetMessages(fakeRepo);

      final page = await getMessages(10);
      final result = page.items;
      expect(page.total, equals(3));
      expect(result.length, equals(3));
      expect(result[0].id, equals(1)); // 10:00
      expect(result[1].id, equals(3)); // 10:02
      expect(result[2].id, equals(2)); // 10:05
    });
  });
}
