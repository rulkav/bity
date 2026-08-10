import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

class DioConnectivityRequestRetrier {
  final Dio dio;
  final Connectivity connectivity;
  final Duration waitTimeout;

  DioConnectivityRequestRetrier({
    required this.dio,
    required this.connectivity,
    this.waitTimeout = const Duration(seconds: 30),
  });

  Future<Response> scheduleRequestRetry(RequestOptions requestOptions) async {
    final currentConnectivity = await connectivity.checkConnectivity();
    if (!_isConnected(currentConnectivity)) {
      await connectivity.onConnectivityChanged
          .firstWhere(_isConnected)
          .timeout(waitTimeout);
    }

    final data = requestOptions.data;
    return dio.fetch(
      requestOptions.copyWith(data: data is FormData ? data.clone() : data),
    );
  }

  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
