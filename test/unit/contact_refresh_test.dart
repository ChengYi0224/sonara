import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/domain/entities/contact.dart';
import 'package:sonara/domain/entities/contact_actions.dart';
import 'package:sonara/domain/entities/memory_event.dart';
import 'package:sonara/domain/repositories/i_contact_repository.dart';
import 'package:sonara/presentation/providers/contact_refresh_provider.dart';

/// 後端依序回這些狀態，模擬背景工作跑了幾輪才結束。
class _Repo implements IContactRepository {
  final List<ContactRefresh> statuses;
  int started = 0;

  _Repo(this.statuses);

  @override
  Future<ContactRefresh> startRefresh(int id) async {
    started++;
    return const ContactRefresh(running: true, step: '正在從 IG 抓私訊');
  }

  @override
  Future<ContactRefresh> refreshStatus(int id) async =>
      statuses.length > 1 ? statuses.removeAt(0) : statuses.first;

  @override
  Future<List<Contact>> getContacts({String? status}) => throw UnimplementedError();
  @override
  Future<Contact> getContact(int id) => throw UnimplementedError();
  @override
  Future<Contact> updateContact(int id, {String? nickname, String? relationshipNote}) =>
      throw UnimplementedError();
  @override
  Future<List<MemoryEvent>> getEvents(int id) => throw UnimplementedError();
  @override
  Future<TrackResult> trackContact(String igAccountId, {int limit = 1000}) => throw UnimplementedError();
}

void main() {
  testWidgets('按下更新後一直看進度，跑完只回報一次結果', (tester) async {
    final repo = _Repo([
      ContactRefresh.idle,
      const ContactRefresh(running: true, step: '正在整理記憶'),
      const ContactRefresh(running: false, newMessages: 3, summaryUpdated: true),
    ]);
    final results = <ContactRefresh>[];
    final notifier = ContactRefreshNotifier(repo, 1, onFinished: results.add);
    await tester.pump();
    expect(notifier.state.running, isFalse);

    await notifier.start();
    expect(notifier.state.step, '正在從 IG 抓私訊');

    await tester.pump(const Duration(seconds: 2));
    expect(notifier.state.step, '正在整理記憶');

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(notifier.state.running, isFalse);
    expect(results.single.newMessages, 3);
    notifier.dispose();
  });

  testWidgets('打開頁面時已經在跑（例如剛追蹤），會接著看進度', (tester) async {
    final repo = _Repo([
      const ContactRefresh(running: true, step: '正在從 IG 抓私訊，已抓 120 則'),
      const ContactRefresh(running: false, newMessages: 120, summaryUpdated: true),
    ]);
    final results = <ContactRefresh>[];
    final notifier = ContactRefreshNotifier(repo, 1, onFinished: results.add);
    await tester.pump();
    expect(notifier.state.step, '正在從 IG 抓私訊，已抓 120 則');

    await tester.pump(const Duration(seconds: 2));
    expect(results.single.newMessages, 120);
    expect(repo.started, 0);
    notifier.dispose();
  });
}
