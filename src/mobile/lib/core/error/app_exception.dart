/// Base exception class for all domain and network errors in the application.
sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.statusCode,
    this.errorCode = 'UNKNOWN_ERROR',
    this.requestId,
  });

  /// Human-readable message explaining the error.
  final String message;

  /// HTTP status code or null if client-side/network level.
  final int? statusCode;

  /// Backend error code identifier (e.g. 'VALIDATION_FAILED', 'UNAUTHORIZED').
  final String errorCode;

  /// Tracing request ID associated with the request.
  final String? requestId;

  @override
  String toString() {
    return 'AppException(statusCode: $statusCode, errorCode: $errorCode, requestId: $requestId)';
  }
}

/// Thrown when the backend returns a 4xx or business logic error.
class ApiException extends AppException {
  const ApiException({
    required super.message,
    super.statusCode,
    super.errorCode = 'API_ERROR',
    super.requestId,
    this.details,
  });

  /// Optional arbitrary payload details from backend.
  final dynamic details;
}

/// Thrown when connection fails, times out, or host is unreachable.
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.statusCode,
    super.errorCode = 'NETWORK_ERROR',
    super.requestId,
  });
}

/// Thrown when 401 Unauthorized occurs.
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.statusCode = 401,
    super.errorCode = 'UNAUTHORIZED',
    super.requestId,
  });
}

/// Thrown when 403 Forbidden occurs (e.g., account blocked/suspended/pending).
class ForbiddenException extends AppException {
  const ForbiddenException({
    required super.message,
    super.statusCode = 403,
    super.errorCode = 'FORBIDDEN',
    super.requestId,
  });
}

/// Thrown when 404 Not Found occurs.
class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.statusCode = 404,
    super.errorCode = 'NOT_FOUND',
    super.requestId,
  });
}

/// Thrown when 503 Service Unavailable occurs (e.g., feature flag disabled/maintenance).
class ServiceUnavailableException extends AppException {
  const ServiceUnavailableException({
    required super.message,
    super.statusCode = 503,
    super.errorCode = 'SERVICE_UNAVAILABLE',
    super.requestId,
  });
}

/// Thrown when a 5xx Internal Server Error occurs.
class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.statusCode = 500,
    super.errorCode = 'SERVER_ERROR',
    super.requestId,
  });
}

/// Thrown for unmapped or unexpected client-side errors.
class UnknownException extends AppException {
  const UnknownException({
    required super.message,
    super.statusCode,
    super.errorCode = 'UNKNOWN_ERROR',
    super.requestId,
    this.cause,
  });

  final dynamic cause;
}
