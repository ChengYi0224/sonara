/// AI 整理的使用者個人檔案。每次聊天都會整份交給 AI，讓它不用被提醒就照你的習慣回應。
class MemoryProfile {
  final String content;
  final DateTime? updatedAt;
  final bool editedByUser;

  const MemoryProfile({this.content = '', this.updatedAt, this.editedByUser = false});

  bool get isEmpty => content.trim().isEmpty;

  /// 依「## 標題」切成段落，段落內以「- 」開頭的行是一條。
  List<({String title, List<String> items})> get sections {
    final result = <({String title, List<String> items})>[];
    String? title;
    var items = <String>[];
    for (final raw in content.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('## ')) {
        if (title != null) result.add((title: title, items: items));
        title = line.substring(3).trim();
        items = [];
      } else if (line.startsWith('- ')) {
        items.add(line.substring(2).trim());
      }
    }
    if (title != null) result.add((title: title, items: items));
    return result;
  }
}
