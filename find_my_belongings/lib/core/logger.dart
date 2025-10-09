import 'dart:developer' as dev;
import 'package:flutter/foundation.dart' show kIsWeb;

// Import dart:io only if not web
// Use conditional import to avoid errors on web
// For non-web: file logging
// ignore: uri_does_not_exist
import 'dart:io' 
  if (dart.library.io) 'dart:io' as io;

import 'package:path_provider/path_provider.dart';

enum LogLevel { debug, info, warning, error }

class AppLogger {
  static bool isEnabled = true;
  static io.File? _logFile;

  static Future<void> init() async {
    if (!kIsWeb) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        _logFile = io.File('${dir.path}/app_logs.txt');
        if (!await _logFile!.exists()) {
          await _logFile!.create(recursive: true);
        }
      } catch (e) {
        dev.log('Logger init failed: $e', name: 'Logger');
      }
    }
  }

  static Future<void> log(String message,
      {LogLevel level = LogLevel.debug, String? tag}) async {
    if (!isEnabled) return;

    final logTag = tag ?? 'APP';
    final timeStamp = DateTime.now().toIso8601String();
    final logMessage =
        '[$timeStamp] [$logTag] [${level.name.toUpperCase()}]: $message';

    // Console log works on all platforms
    switch (level) {
      case LogLevel.debug:
        dev.log(logMessage, name: logTag, level: 0);
        break;
      case LogLevel.info:
        dev.log(logMessage, name: logTag, level: 800);
        break;
      case LogLevel.warning:
        dev.log(logMessage, name: logTag, level: 900);
        break;
      case LogLevel.error:
        dev.log(logMessage, name: logTag, level: 1000);
        break;
    }

    // Write to file only on non-web
    if (!kIsWeb && _logFile != null) {
      try {
        await _logFile!.writeAsString('$logMessage\n',
            mode: io.FileMode.append); // use io.FileMode
      } catch (e) {
        dev.log('Failed to write log to file: $e', name: 'Logger');
      }
    }
  }

  static Future<void> d(String message, {String? tag}) =>
      log(message, level: LogLevel.debug, tag: tag);
  static Future<void> i(String message, {String? tag}) =>
      log(message, level: LogLevel.info, tag: tag);
  static Future<void> w(String message, {String? tag}) =>
      log(message, level: LogLevel.warning, tag: tag);
  static Future<void> e(String message, {String? tag}) =>
      log(message, level: LogLevel.error, tag: tag);
}
