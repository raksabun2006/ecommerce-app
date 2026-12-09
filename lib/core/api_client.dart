import 'package:dio/dio.dart';
import 'api_config.dart';

typedef TokenGetter = String? Function();
typedef RefreshHandler = Future<String?> Function();

class ApiClient {
  late final Dio dio;
  TokenGetter? _tokenGetter;
  RefreshHandler? _onUnauthorizedRefresh;
  bool _isRefreshing = false;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokenGetter?.call();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthRoute =
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');

          if (statusCode == 401 &&
              !isAuthRoute &&
              !_isRefreshing &&
              _onUnauthorizedRefresh != null &&
              error.requestOptions.extra['retried'] != true) {
            _isRefreshing = true;
            try {
              final newToken = await _onUnauthorizedRefresh!();
              if (newToken != null && newToken.isNotEmpty) {
                final req = error.requestOptions;
                req.headers['Authorization'] = 'Bearer $newToken';
                req.extra['retried'] = true;
                final retryResponse = await dio.fetch<dynamic>(req);
                _isRefreshing = false;
                return handler.resolve(retryResponse);
              }
            } catch (_) {
              // Fall through to original error
            } finally {
              _isRefreshing = false;
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  void configureAuth({
    required TokenGetter tokenGetter,
    required RefreshHandler onUnauthorizedRefresh,
  }) {
    _tokenGetter = tokenGetter;
    _onUnauthorizedRefresh = onUnauthorizedRefresh;
  }

  static String extractErrorMessage(Object error, {bool isKhmer = true}) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message']?.toString();
        if (msg != null && msg.trim().isNotEmpty) return msg;
        final err = data['error']?.toString();
        if (err != null && err.trim().isNotEmpty) return err;
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          return errors.values.first.toString();
        }
      } else if (data is String && data.trim().isNotEmpty && data.length < 180) {
        return data;
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return isKhmer
            ? 'មិនអាចភ្ជាប់ទៅម៉ាស៊ីនមេបានទេ សូមពិនិត្យអ៊ីនធឺណិតរបស់អ្នក'
            : 'Unable to connect to the server. Please check your internet connection.';
      }
      if (error.response?.statusCode == 401) {
        return isKhmer
            ? 'សូមចូលគណនីឡើងវិញ (Session ផុតកំណត់)'
            : 'Session expired. Please sign in again.';
      }
      if (error.response?.statusCode == 403) {
        return isKhmer
            ? 'អ្នកមិនមានសិទ្ធិចូលប្រើមុខងារនេះទេ'
            : 'You do not have permission for this action.';
      }
      return error.message ??
          (isKhmer ? 'មានបញ្ហាកើតឡើង សូមព្យាយាមម្តងទៀត' : 'Something went wrong.');
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
