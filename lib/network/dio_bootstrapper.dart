part of '../common/di/injector_module.dart';

class _DioBootstrapper {
  Future<Dio> setupDio() async {
    final credentials = await loadCredentials();
    final dio = Dio(BaseOptions(baseUrl: credentials.apiBaseUrl));
    final refreshDio = Dio(BaseOptions(baseUrl: credentials.apiBaseUrl));
    dio.interceptors.addAll([
      RetryOnConnectionChangeInterceptor(
        requestRetrier: DioConnectivityRequestRetrier(
          dio: dio,
          connectivity: Connectivity(),
        ),
      ),
      RefreshTokenInterceptor(
        requestRetrier: DioTokenRequestRetrier(
          dio,
          refreshDio,
          refreshTokenPath: credentials.refreshTokenPath,
          refreshTokenRequestField: credentials.refreshTokenRequestField,
          accessTokenResponseField: credentials.accessTokenResponseField,
          refreshTokenResponseField: credentials.refreshTokenResponseField,
        ),
      ),
    ]);

    return dio;
  }
}
