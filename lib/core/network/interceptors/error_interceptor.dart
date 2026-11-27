import 'package:dio/dio.dart';
import '../../error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  /// 已登入狀態下收到 401 時通知（登入端點本身的 401 不算）。
  final void Function()? onUnauthorized;

  ErrorInterceptor({this.onUnauthorized});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    final statusCode = response?.statusCode;

    String errorMessage = 'Unexpected network error occurred';
    final responseData = response?.data;
    if (responseData is Map<String, dynamic> && responseData.containsKey('detail')) {
      errorMessage = responseData['detail'].toString();
    } else if (err.message != null && err.message!.isNotEmpty) {
      errorMessage = err.message!;
    }

    if (statusCode == 401) {
      if (!err.requestOptions.path.startsWith('/auth/')) {
        onUnauthorized?.call();
      }
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: response,
          error: AuthException(message: errorMessage),
          type: err.type,
        ),
      );
      return;
    }

    if (statusCode != null && statusCode >= 400 && statusCode < 600) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: response,
          error: ServerException(message: errorMessage, statusCode: statusCode),
          type: err.type,
        ),
      );
      return;
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: response,
        error: NetworkException(message: errorMessage),
        type: err.type,
      ),
    );
  }
}
