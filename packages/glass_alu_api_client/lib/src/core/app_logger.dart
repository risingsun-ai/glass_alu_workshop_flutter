import 'package:logger/logger.dart';

/// Structured enterprise diagnostic logger for network, auth, cache, and sync events.
class ApiLogger {
  final Logger _logger;
  final bool enabled;

  ApiLogger({this.enabled = true})
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 5,
            lineLength: 100,
            colors: true,
            printEmojis: false,
          ),
        );

  void debug(String message) {
    if (enabled) _logger.d('[GlassAluAPI] $message');
  }

  void info(String message) {
    if (enabled) _logger.i('[GlassAluAPI] $message');
  }

  void warn(String message) {
    if (enabled) _logger.w('[GlassAluAPI] $message');
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (enabled) _logger.e('[GlassAluAPI] $message', error: error, stackTrace: stackTrace);
  }
}
