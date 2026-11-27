import '../entities/message.dart';

class MessagePage {
  final List<Message> items;

  /// 伺服器回傳的總筆數（X-Total-Count），缺少時為 null。
  final int? total;

  const MessagePage({required this.items, this.total});
}

abstract class IMessageRepository {
  Future<MessagePage> getMessages(
    int contactId, {
    int limit = 50,
    int offset = 0,
  });
}
