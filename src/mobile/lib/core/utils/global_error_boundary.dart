import 'package:flutter/material.dart';
import 'package:healthdastaan/core/error/app_exception.dart';

/// Global error boundary catching uncaught widget build errors
/// and displaying a graceful fallback recovery screen without leaking sensitive stack traces.
class GlobalErrorBoundary extends StatefulWidget {
  const GlobalErrorBoundary({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<GlobalErrorBoundary> createState() => _GlobalErrorBoundaryState();
}

class _GlobalErrorBoundaryState extends State<GlobalErrorBoundary> {
  FlutterErrorDetails? _errorDetails;

  @override
  void initState() {
    super.initState();
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _errorDetails = details;
            });
          }
        });
      }
      originalOnError?.call(details);
    };
  }

  void _resetError() {
    setState(() {
      _errorDetails = null;
    });
  }

  String _sanitizeErrorMessage(FlutterErrorDetails details) {
    final exception = details.exception;
    if (exception is AppException) {
      final reqId = exception.requestId != null
          ? ' (Request ID: ${exception.requestId})'
          : '';
      return 'An application error occurred$reqId. Please reload the screen.';
    }
    return 'An unexpected clinical application error occurred. Please reload the screen.';
  }

  @override
  Widget build(BuildContext context) {
    final details = _errorDetails;
    if (details != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.healing_outlined,
                      size: 64,
                      color: Color(0xFF93000A),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Something went wrong',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF121D27),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _sanitizeErrorMessage(details),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF434750),
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _resetError,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reload Screen'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return widget.child;
  }
}
