import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart' as log_lib;
import 'package:stack_trace/stack_trace.dart';

class Logger {
  static final Logger _instance = Logger._internal();
  static Logger get instance => _instance;
  Logger._internal();

  log_lib.Logger? _logger;
  File? _logFile;
  IOSink? _sink;
  bool _isDebug = kDebugMode;

  Future<void> init({bool isDebug = kDebugMode}) async {
    _isDebug = isDebug;
    try {
      if (!kIsWeb) {
        final dir = await getApplicationDocumentsDirectory();
        final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
        _logFile = File('${dir.path}/app_logs_$date.txt');

        // Rotate logs: Keep only last 7 days
        _rotateLogs(dir);

        // Open sink for safe appending
        _sink = _logFile!.openWrite(mode: FileMode.append);
      }

      _logger = log_lib.Logger(
        printer: log_lib.PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 8,
          lineLength: 120,
          colors: true,
          printEmojis: true,
          dateTimeFormat: log_lib.DateTimeFormat.onlyTimeAndSinceStart,
        ),
        output: log_lib.MultiOutput([
          log_lib.ConsoleOutput(),
          if (_sink != null) _FileOutput(_sink!),
        ]),
      );

      i('Logger', "Initialized. Log file: ${_logFile?.path}");
    } catch (e) {
      debugPrint("Logger initialization failed: $e");
    }
  }

  void _rotateLogs(Directory dir) {
    try {
      final files =
          dir.listSync().where((f) => f.path.contains('app_logs_')).toList();
      if (files.length > 7) {
        files.sort((a, b) => a.path.compareTo(b.path));
        for (var i = 0; i < files.length - 7; i++) {
          files[i].deleteSync();
        }
      }
    } catch (e) {
      debugPrint("Log rotation failed: $e");
    }
  }

  void d(String tag, String message) {
    if (!_isDebug) return;
    _logger?.d("[$tag] $message");
  }

  void i(String tag, String message) {
    _logger?.i("[$tag] $message");
  }

  void w(String tag, String message) {
    _logger?.w("[$tag] $message");
  }

  void e(String tag, String message, {dynamic error, StackTrace? stackTrace}) {
    _logger?.e("[$tag] $message", error: error, stackTrace: stackTrace);
  }

  // Deprecated: for backward compatibility
  void log(String tag, String message) {
    i(tag, message);
  }

  Future<String> readLogs() async {
    if (_logFile != null && await _logFile!.exists()) {
      try {
        await _sink?.flush();
        return await _logFile!.readAsString();
      } catch (e) {
        return "Error reading logs: $e";
      }
    }
    return "No logs found.";
  }

  Future<void> clearLogs() async {
    if (_logFile != null) {
      await _sink?.close();
      await _logFile!.writeAsString("");
      _sink = _logFile!.openWrite(mode: FileMode.append);

      // Re-init logger with new sink
      _logger = log_lib.Logger(
        printer: log_lib.PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 8,
          lineLength: 120,
          colors: true,
          printEmojis: true,
          dateTimeFormat: log_lib.DateTimeFormat.onlyTimeAndSinceStart,
        ),
        output: log_lib.MultiOutput([
          log_lib.ConsoleOutput(),
          if (_sink != null) _FileOutput(_sink!),
        ]),
      );
    }
  }

  void dispose() {
    _sink?.close();
    _logger?.close();
  }
}

class _FileOutput extends log_lib.LogOutput {
  final IOSink sink;

  _FileOutput(this.sink);

  @override
  void output(log_lib.OutputEvent event) {
    for (var line in event.lines) {
      sink.writeln(line);
    }
  }
}
