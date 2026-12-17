import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Interceptor that attaches a unique UUID v4 as `X-Request-Id` header to every request.
class RequestIdInterceptor extends Interceptor {
  RequestIdInterceptor({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  static const String headerKey = 'X-Request-Id';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!options.headers.containsKey(headerKey) ||
        options.headers[headerKey] == null ||
        options.headers[headerKey].toString().isEmpty) {
      options.headers[headerKey] = _uuid.v4();
    }
    handler.next(options);
  }
}
