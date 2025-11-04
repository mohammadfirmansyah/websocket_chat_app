// server_manager.dart
// Utility to automatically start and manage Socket.IO server
// Checks server status and launches server process if offline
// Provides status monitoring and error handling

import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ServerManager {
  static const String serverUrl = 'http://localhost:3000';
  static Process? _serverProcess;
  static bool _isServerRunning = false;

  /// Check if server is online by pinging health endpoint
  static Future<bool> isServerOnline() async {
    try {
      final response = await http
          .get(Uri.parse('$serverUrl/api/server/info'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Start server process automatically
  /// Returns true if server started successfully or already running
  static Future<bool> startServer() async {
    try {
      // Check if server is already running
      final isOnline = await isServerOnline();
      if (isOnline) {
        debugPrint('[ServerManager] Server is already running');
        _isServerRunning = true;
        return true;
      }

      debugPrint('[ServerManager] Server is offline, attempting to start...');

      // Web platform cannot start server process
      if (kIsWeb) {
        debugPrint(
          '[ServerManager] ERROR: Cannot start server from web platform',
        );
        debugPrint(
          '[ServerManager] Please start server manually: cd server && npm start',
        );
        return false;
      }

      // Get the project root directory - try multiple approaches
      String projectRoot = Directory.current.path;

      // If running from build directory, go up to project root
      if (projectRoot.contains(
        '${Platform.pathSeparator}build${Platform.pathSeparator}',
      )) {
        // Navigate up from build directory to project root
        final buildIndex = projectRoot.indexOf(
          '${Platform.pathSeparator}build${Platform.pathSeparator}',
        );
        projectRoot = projectRoot.substring(0, buildIndex);
      }

      debugPrint('[ServerManager] Project root: $projectRoot');

      final serverPath = '$projectRoot${Platform.pathSeparator}server';
      debugPrint('[ServerManager] Server path: $serverPath');

      // Check if server directory exists
      if (!await Directory(serverPath).exists()) {
        debugPrint(
          '[ServerManager] ERROR: Server directory not found at $serverPath',
        );
        debugPrint(
          '[ServerManager] Current directory: ${Directory.current.path}',
        );

        // Try alternative paths
        final altServerPath =
            '${Directory.current.path}${Platform.pathSeparator}..${Platform.pathSeparator}..${Platform.pathSeparator}..${Platform.pathSeparator}server';
        if (await Directory(altServerPath).exists()) {
          debugPrint(
            '[ServerManager] Found server at alternative path: $altServerPath',
          );
          return await _startServerProcess(altServerPath);
        }

        return false;
      }

      // Check if node_modules exists
      final nodeModulesPath =
          '$serverPath${Platform.pathSeparator}node_modules';
      if (!await Directory(nodeModulesPath).exists()) {
        debugPrint(
          '[ServerManager] ERROR: node_modules not found at $nodeModulesPath',
        );
        debugPrint(
          '[ServerManager] Please run "npm install" in server directory.',
        );
        return false;
      }

      return await _startServerProcess(serverPath);
    } catch (e) {
      debugPrint('[ServerManager] ERROR starting server: $e');
      return false;
    }
  }

  /// Internal method to start server process
  static Future<bool> _startServerProcess(String serverPath) async {
    try {
      // Determine the command based on platform
      String executable;
      List<String> arguments;

      if (Platform.isWindows) {
        // Windows: Use npm directly in server directory
        executable = 'npm';
        arguments = ['start'];
      } else {
        // Unix-like systems (Linux, macOS)
        executable = 'npm';
        arguments = ['start'];
      }

      // Start the server process
      debugPrint(
        '[ServerManager] Starting server with command: $executable ${arguments.join(" ")} in $serverPath',
      );

      _serverProcess = await Process.start(
        executable,
        arguments,
        workingDirectory: serverPath,
        mode: ProcessStartMode.detached,
        runInShell: true,
      );

      // Wait a moment for server to start
      await Future.delayed(const Duration(seconds: 3));

      // Verify server started successfully
      final isStarted = await isServerOnline();
      if (isStarted) {
        debugPrint('[ServerManager] ✅ Server started successfully');
        _isServerRunning = true;
        return true;
      } else {
        debugPrint('[ServerManager] ❌ Server failed to start (not responding)');
        return false;
      }
    } catch (e) {
      debugPrint('[ServerManager] ERROR starting server: $e');
      return false;
    }
  }

  /// Stop server process if running
  static Future<void> stopServer() async {
    if (_serverProcess != null) {
      debugPrint('[ServerManager] Stopping server process...');
      _serverProcess!.kill();
      _serverProcess = null;
      _isServerRunning = false;
    }
  }

  /// Get server running status
  static bool get isRunning => _isServerRunning;

  /// Monitor server status with periodic checks
  static Stream<bool> monitorServerStatus({
    Duration interval = const Duration(seconds: 5),
  }) async* {
    while (true) {
      final isOnline = await isServerOnline();
      yield isOnline;
      await Future.delayed(interval);
    }
  }

  /// Initialize server - check status and auto-start if needed
  /// This should be called when app starts
  static Future<ServerStatus> initialize() async {
    debugPrint('[ServerManager] Initializing server...');

    // First check if server is already running
    final isOnline = await isServerOnline();
    if (isOnline) {
      debugPrint('[ServerManager] Server is already online');
      _isServerRunning = true;
      return ServerStatus.alreadyRunning;
    }

    // Try to start server
    final started = await startServer();
    if (started) {
      return ServerStatus.started;
    } else {
      return ServerStatus.failed;
    }
  }
}

/// Server status enum for initialization result
enum ServerStatus { alreadyRunning, started, failed }
