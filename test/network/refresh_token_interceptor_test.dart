import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc_project_starter/network/refresh_token/dio_token_request_retrier.dart';
import 'package:flutter_bloc_project_starter/network/refresh_token/refresh_token_interceptor.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      '_auth_token_key': 'old-access-token',
      '_refresh_token_key': 'old-refresh-token',
      '_stay_logged_in_key': 'true',
    });
  });

  test(
    'refreshes once and replays concurrent requests with the new token',
    () async {
      final apiRequests = <RequestOptions>[];
      final refreshRequests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));

      dio.httpClientAdapter = _CallbackAdapter((options) {
        apiRequests.add(options);
        final token = options.headers[authorizationHeader];
        return _jsonResponse(token == 'Bearer new-access-token' ? 200 : 401);
      });
      refreshDio.httpClientAdapter = _CallbackAdapter((options) {
        refreshRequests.add(options);
        return _jsonResponse(
          200,
          body:
              '{"accessToken":"new-access-token",'
              '"refreshToken":"new-refresh-token"}',
        );
      });
      dio.interceptors.add(
        RefreshTokenInterceptor(
          requestRetrier: DioTokenRequestRetrier(
            dio,
            refreshDio,
            refreshTokenPath: '/auth/refresh',
          ),
        ),
      );

      final responses = await Future.wait([
        dio.get<dynamic>('/first', queryParameters: {'page': 1}),
        dio.get<dynamic>('/second', queryParameters: {'page': 2}),
      ]);

      expect(
        responses.map((response) => response.statusCode),
        everyElement(200),
      );
      expect(refreshRequests, hasLength(1));
      expect(refreshRequests.single.path, '/auth/refresh');
      expect(refreshRequests.single.data, {
        'refreshToken': 'old-refresh-token',
      });
      expect(apiRequests, hasLength(4));
      expect(
        apiRequests.where(
          (request) =>
              request.headers[authorizationHeader] == 'Bearer new-access-token',
        ),
        hasLength(2),
      );
      expect(apiRequests.last.extra[authRetryKey], isTrue);
    },
  );

  test('replays FormData without dropping request options', () async {
    final apiRequests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));

    dio.httpClientAdapter = _CallbackAdapter((options) {
      apiRequests.add(options);
      return _jsonResponse(apiRequests.length == 1 ? 401 : 200);
    });
    refreshDio.httpClientAdapter = _CallbackAdapter(
      (_) => _jsonResponse(200, body: '{"accessToken":"new-access-token"}'),
    );
    dio.interceptors.add(
      RefreshTokenInterceptor(
        requestRetrier: DioTokenRequestRetrier(
          dio,
          refreshDio,
          refreshTokenPath: '/auth/refresh',
        ),
      ),
    );

    await dio.post<dynamic>(
      '/upload',
      data: FormData.fromMap({'name': 'John Ethar'}),
      queryParameters: {'draft': true},
      options: Options(headers: {'x-request-id': 'request-id'}),
    );

    expect(apiRequests, hasLength(2));
    final replay = apiRequests.last;
    expect(replay.method, 'POST');
    expect(replay.path, '/upload');
    expect(replay.queryParameters, {'draft': true});
    expect(replay.headers['x-request-id'], 'request-id');
    expect(replay.data, isA<FormData>());
    final replayFields = (replay.data as FormData).fields;
    expect(replayFields, hasLength(1));
    expect(replayFields.single.key, 'name');
    expect(replayFields.single.value, 'John Ethar');
  });
}

class _CallbackAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) callback;

  _CallbackAdapter(this.callback);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return callback(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(int statusCode, {String body = '{}'}) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
