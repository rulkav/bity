import 'package:dio/dio.dart';

import '../../common/services/secure_cache.dart';

const String authorizationHeader = 'Authorization';
const String authRetryKey = 'authRetry';

String? readAuthorizationHeader(Map<String, dynamic> headers) {
  for (final entry in headers.entries) {
    if (entry.key.toLowerCase() == authorizationHeader.toLowerCase()) {
      return entry.value?.toString();
    }
  }
  return null;
}

void replaceAuthorizationHeader(
  Map<String, dynamic> headers,
  String? authToken,
) {
  headers.removeWhere(
    (key, _) => key.toLowerCase() == authorizationHeader.toLowerCase(),
  );
  if (authToken != null && authToken.isNotEmpty) {
    headers[authorizationHeader] = 'Bearer $authToken';
  }
}

class DioTokenRequestRetrier with SecureStorageMixin {
  final Dio _dio;
  final Dio _refreshDio;
  final String? refreshTokenPath;
  final String refreshTokenRequestField;
  final String accessTokenResponseField;
  final String refreshTokenResponseField;

  Future<bool>? _refreshInProgress;

  DioTokenRequestRetrier(
    this._dio,
    this._refreshDio, {
    required this.refreshTokenPath,
    this.refreshTokenRequestField = 'refreshToken',
    this.accessTokenResponseField = 'accessToken',
    this.refreshTokenResponseField = 'refreshToken',
  });

  Future<Response<dynamic>> retryRequest(RequestOptions requestOptions) async {
    final authToken = await readAuthToken();
    final requestHeaders = Map<String, dynamic>.from(requestOptions.headers);
    replaceAuthorizationHeader(requestHeaders, authToken);

    final requestExtra = Map<String, dynamic>.from(requestOptions.extra)
      ..[authRetryKey] = true;
    final data = requestOptions.data;

    return _dio.fetch<dynamic>(
      requestOptions.copyWith(
        data: data is FormData ? data.clone() : data,
        headers: requestHeaders,
        extra: requestExtra,
      ),
    );
  }

  Future<bool> handleTokensChange() {
    final refreshInProgress = _refreshInProgress;
    if (refreshInProgress != null) {
      return refreshInProgress;
    }

    final refresh = _refreshTokens();
    _refreshInProgress = refresh;
    return refresh.whenComplete(() => _refreshInProgress = null);
  }

  Future<bool> _refreshTokens() async {
    final path = refreshTokenPath;
    final refreshToken = await readRefreshToken();
    if (path == null || path.isEmpty || refreshToken.isEmpty) {
      return false;
    }

    try {
      final response = await _refreshDio.post<dynamic>(
        path,
        data: <String, String>{refreshTokenRequestField: refreshToken},
      );
      final responseData = response.data;
      if (response.statusCode != 200 || responseData is! Map) {
        return false;
      }

      final accessToken = responseData[accessTokenResponseField];
      final newRefreshToken = responseData[refreshTokenResponseField];
      if (accessToken is! String || accessToken.isEmpty) {
        return false;
      }

      await writeAuthToken(accessToken);
      if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
        await writeRefreshToken(newRefreshToken);
      }
      return true;
    } on DioException {
      return false;
    }
  }
}
