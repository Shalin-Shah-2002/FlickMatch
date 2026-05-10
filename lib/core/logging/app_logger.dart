import 'dart:convert';
import 'dart:developer' as developer;

enum AppLogLevel { trace, debug, info, warn, error, fatal }

class AppLogger {
  const AppLogger._();

  static const String _logName = 'flickmatch';

  static void trace(
    String event, {
    String layer = 'app',
    Map<String, Object?> data = const {},
  }) {
    _write(level: AppLogLevel.trace, event: event, layer: layer, data: data);
  }

  static void debug(
    String event, {
    String layer = 'app',
    Map<String, Object?> data = const {},
  }) {
    _write(level: AppLogLevel.debug, event: event, layer: layer, data: data);
  }

  static void info(
    String event, {
    String layer = 'app',
    Map<String, Object?> data = const {},
  }) {
    _write(level: AppLogLevel.info, event: event, layer: layer, data: data);
  }

  static void warn(
    String event, {
    String layer = 'app',
    Map<String, Object?> data = const {},
  }) {
    _write(level: AppLogLevel.warn, event: event, layer: layer, data: data);
  }

  static void error(
    String event, {
    String layer = 'app',
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    _write(
      level: AppLogLevel.error,
      event: event,
      layer: layer,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void dbRequest({
    required String operation,
    required String path,
    Object? request,
  }) {
    info(
      'db_request',
      layer: 'database',
      data: <String, Object?>{
        'operation': operation,
        'path': path,
        'req': request,
      },
    );
  }

  static void dbResponse({
    required String operation,
    required String path,
    Object? response,
    int? durationMs,
  }) {
    info(
      'db_response',
      layer: 'database',
      data: <String, Object?>{
        'operation': operation,
        'path': path,
        'res': response,
        'durationMs': durationMs,
      },
    );
  }

  static void dbError({
    required String operation,
    required String path,
    required Object error,
    required StackTrace stackTrace,
    int? durationMs,
  }) {
    _write(
      level: AppLogLevel.error,
      event: 'db_error',
      layer: 'database',
      data: <String, Object?>{
        'operation': operation,
        'path': path,
        'durationMs': durationMs,
      },
      error: error,
      stackTrace: stackTrace,
    );
  }

  static Future<T> runAsync<T>({
    required String function,
    String layer = 'app',
    Map<String, Object?> request = const {},
    required Future<T> Function() action,
    Object? Function(T value)? responseMapper,
  }) async {
    final started = DateTime.now();
    trace(
      'function_start',
      layer: layer,
      data: <String, Object?>{'function': function, 'req': request},
    );

    try {
      final result = await action();
      final duration = DateTime.now().difference(started).inMilliseconds;
      trace(
        'function_success',
        layer: layer,
        data: <String, Object?>{
          'function': function,
          'durationMs': duration,
          'res': responseMapper != null
              ? responseMapper(result)
              : _defaultResponse(result),
        },
      );
      return result;
    } catch (error, stackTrace) {
      final duration = DateTime.now().difference(started).inMilliseconds;
      _write(
        level: AppLogLevel.error,
        event: 'function_error',
        layer: layer,
        data: <String, Object?>{
          'function': function,
          'durationMs': duration,
          'req': request,
        },
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  static T runSync<T>({
    required String function,
    String layer = 'app',
    Map<String, Object?> request = const {},
    required T Function() action,
    Object? Function(T value)? responseMapper,
  }) {
    final started = DateTime.now();
    trace(
      'function_start',
      layer: layer,
      data: <String, Object?>{'function': function, 'req': request},
    );

    try {
      final result = action();
      final duration = DateTime.now().difference(started).inMilliseconds;
      trace(
        'function_success',
        layer: layer,
        data: <String, Object?>{
          'function': function,
          'durationMs': duration,
          'res': responseMapper != null
              ? responseMapper(result)
              : _defaultResponse(result),
        },
      );
      return result;
    } catch (error, stackTrace) {
      final duration = DateTime.now().difference(started).inMilliseconds;
      _write(
        level: AppLogLevel.error,
        event: 'function_error',
        layer: layer,
        data: <String, Object?>{
          'function': function,
          'durationMs': duration,
          'req': request,
        },
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  static Object? _defaultResponse(Object? response) {
    if (response == null) {
      return const <String, Object?>{'status': 'ok'};
    }
    return response;
  }

  static void _write({
    required AppLogLevel level,
    required String event,
    required String layer,
    required Map<String, Object?> data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final payload = <String, Object?>{
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'level': _levelName(level),
      'layer': layer,
      'event': event,
      if (data.isNotEmpty) 'data': _sanitizeMap(data),
      if (error != null) 'error': error.toString(),
    };

    developer.log(
      jsonEncode(payload),
      name: _logName,
      level: _developerLevel(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  static Map<String, Object?> _sanitizeMap(Map<String, Object?> input) {
    final output = <String, Object?>{};
    for (final entry in input.entries) {
      output[entry.key] = _sanitizeValue(entry.value, keyHint: entry.key);
    }
    return output;
  }

  static Object? _sanitizeValue(Object? value, {String? keyHint}) {
    if (_isSensitiveKey(keyHint)) {
      return '***REDACTED***';
    }

    if (value == null ||
        value is num ||
        value is bool ||
        value is String ||
        value is Enum) {
      return value is Enum ? value.name : value;
    }

    if (value is DateTime) {
      return value.toUtc().toIso8601String();
    }

    if (value is Map) {
      final map = <String, Object?>{};
      for (final entry in value.entries) {
        final key = entry.key.toString();
        map[key] = _sanitizeValue(entry.value, keyHint: key);
      }
      return map;
    }

    if (value is Iterable) {
      return value.map((item) => _sanitizeValue(item)).toList(growable: false);
    }

    return value.toString();
  }

  static bool _isSensitiveKey(String? key) {
    if (key == null) {
      return false;
    }
    final normalized = key.toLowerCase();
    return normalized.contains('password') ||
        normalized.contains('passcode') ||
        normalized.contains('secret') ||
        normalized.contains('token') ||
        normalized.contains('api_key') ||
        normalized.contains('apikey') ||
        normalized.contains('access_key') ||
        normalized.contains('authorization') ||
        normalized.contains('credential');
  }

  static String _levelName(AppLogLevel level) {
    return switch (level) {
      AppLogLevel.trace => 'TRACE',
      AppLogLevel.debug => 'DEBUG',
      AppLogLevel.info => 'INFO',
      AppLogLevel.warn => 'WARN',
      AppLogLevel.error => 'ERROR',
      AppLogLevel.fatal => 'FATAL',
    };
  }

  static int _developerLevel(AppLogLevel level) {
    return switch (level) {
      AppLogLevel.trace => 300,
      AppLogLevel.debug => 500,
      AppLogLevel.info => 800,
      AppLogLevel.warn => 900,
      AppLogLevel.error => 1000,
      AppLogLevel.fatal => 1200,
    };
  }
}
