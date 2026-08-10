import 'package:dio/dio.dart';

import '../../common/services/secure_cache.dart';
import 'dio_token_request_retrier.dart';

class RefreshTokenInterceptor extends QueuedInterceptor
    with SecureStorageMixin {
  final DioTokenRequestRetrier requestRetrier;

  RefreshTokenInterceptor({required this.requestRetrier});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final authToken = await readAuthToken();
    replaceAuthorizationHeader(options.headers, authToken);
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!await _shouldRefreshToken(err)) {
      handler.next(err);
      return;
    }

    try {
      final currentToken = await readAuthToken();
      final failedAuthorization = readAuthorizationHeader(
        err.requestOptions.headers,
      );
      final currentAuthorization = currentToken == null || currentToken.isEmpty
          ? null
          : 'Bearer $currentToken';

      final tokenWasAlreadyRefreshed =
          currentAuthorization != null &&
          failedAuthorization != currentAuthorization;
      if (tokenWasAlreadyRefreshed ||
          await requestRetrier.handleTokensChange()) {
        handler.resolve(await requestRetrier.retryRequest(err.requestOptions));
        return;
      }

      await deleteTokens();
      handler.next(err);
    } on DioException catch (retryError) {
      handler.reject(retryError);
    }
  }

  Future<bool> _shouldRefreshToken(DioException err) async {
    return err.response?.statusCode == 401 &&
        err.requestOptions.extra[authRetryKey] != true &&
        await isStayLogged();
  }
}
