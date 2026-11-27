class DateFormatter {
  static String formatShortDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day ${formatTimeOnly(local)}';
  }

  static String formatTimeOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatMonthDay(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.month}/${local.day}';
  }

  /// 「剛剛」「5 分鐘前」「3 小時前」「昨天」「4 天前」，超過一週回傳日期。
  static String relative(DateTime dateTime, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(dateTime.toLocal());
    if (diff.isNegative || diff.inMinutes < 1) return '剛剛';
    if (diff.inHours < 1) return '${diff.inMinutes} 分鐘前';
    if (diff.inDays < 1) return '${diff.inHours} 小時前';
    if (diff.inDays == 1) return '昨天';
    if (diff.inDays < 7) return '${diff.inDays} 天前';
    return formatShortDate(dateTime);
  }

  static String formatShortDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}/$month/$day';
  }

  /// 清單分組標題：「今天」「昨天」「9月28日 週六」。
  static String dayHeader(DateTime dateTime, {DateTime? now}) {
    final local = dateTime.toLocal();
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final day = DateTime(local.year, local.month, local.day);
    final delta = today.difference(day).inDays;
    if (delta == 0) return '今天';
    if (delta == 1) return '昨天';
    const weekdays = ['週一', '週二', '週三', '週四', '週五', '週六', '週日'];
    final prefix = local.year == current.year ? '' : '${local.year}年';
    return '$prefix${local.month}月${local.day}日 ${weekdays[local.weekday - 1]}';
  }

  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
