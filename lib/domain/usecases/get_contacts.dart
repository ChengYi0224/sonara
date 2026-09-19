import '../entities/contact.dart';
import '../repositories/i_contact_repository.dart';

class GetContacts {
  final IContactRepository repository;

  const GetContacts(this.repository);

  Future<List<Contact>> call({String? status}) async {
    final contacts = await repository.getContacts(status: status);

    // 業務邏輯：排序（優先顯示有最後同步時間且較新者）
    final sortedList = List<Contact>.from(contacts)
      ..sort((a, b) {
        if (a.lastSyncedAt == null && b.lastSyncedAt == null) return 0;
        if (a.lastSyncedAt == null) return 1;
        if (b.lastSyncedAt == null) return -1;
        return b.lastSyncedAt!.compareTo(a.lastSyncedAt!);
      });

    return sortedList;
  }
}
