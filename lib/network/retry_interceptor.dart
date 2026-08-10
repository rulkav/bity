import 'dart:io';

import 'package:dio/dio.dart';

import '../common/services/services.dart';
import 'dio_connectivity_request_retrier.dart';

class RetryOnConnectionChangeInterceptor extends Interceptor {
  final DioConnectivityRequestRetrier requestRetrier;

  RetryOnConnectionChangeInterceptor({required this.requestRetrier});

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_shouldRetry(err)) {
      try {
        handler.resolve(
          await requestRetrier.scheduleRequestRetry(err.requestOptions),
        );
        return;
      } catch (e) {
        // Let any new error from the retrier pass through
        handler.reject(err);
        return;
      }
    }
    // Let the error pass through if it's not the error we're looking for
    handler.next(err);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log.fine('onRequest: ${options.method}');
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log.fine('onResponse: ${response.data}');
    return handler.next(response);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.unknown && err.error is SocketException);
  }
}
