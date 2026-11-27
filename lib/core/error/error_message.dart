import 'package:dio/dio.dart';

import 'exceptions.dart';

/// 將任何例外轉成可以直接顯示給使用者的中文訊息。
String describeError(Object error) {
  final inner = error is DioException ? error.error ?? error : error;

  if (inner is AuthException) return '登入已失效，請重新登入';
  if (inner is ServerException) {
    switch (inner.statusCode) {
      case 404:
        return '找不到資料（404）';
      case 429:
        // 後端的 detail 會帶等待時間（例如「請 8 分鐘後再試」），比通用訊息有用
        return inner.message.isNotEmpty ? inner.message : '操作太頻繁了，稍等一下再試';
      case 500:
      case 502:
      case 503:
        return '伺服器暫時無法處理，請稍後再試';
    }
    return inner.message;
  }
  if (inner is NetworkException || error is DioException) {
    final type = error is DioException ? error.type : null;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.sendTimeout) {
      return '連線逾時，請確認網路後再試';
    }
    return '無法連線到伺服器';
  }
  if (inner is ArgumentError) return inner.message?.toString() ?? '輸入資料有誤';
  return inner.toString();
}

/// 取得 HTTP 狀態碼（非 HTTP 錯誤回傳 null）。
int? statusCodeOf(Object error) {
  final inner = error is DioException ? error.error : error;
  if (inner is ServerException) return inner.statusCode;
  if (inner is AuthException) return 401;
  if (error is DioException) return error.response?.statusCode;
  return null;
}
