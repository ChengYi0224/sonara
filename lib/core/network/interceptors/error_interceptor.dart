import 'package:dio/dio.dart';
import '../../error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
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
