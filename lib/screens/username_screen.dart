// username_screen.dart
// Entry screen where users enter their username with validation
// Prevents access to chat without valid username
// Features: username validation, availability check, auto-login with saved session, auto-start server

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../providers/theme_provider.dart';
import '../utils/colors.dart';
import '../utils/server_manager.dart';
import 'chat_screen.dart';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({Key? key}) : super(key: key);

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final FocusNode _usernameFocus = FocusNode();

  String _error = '';
  bool _isLoading = false;
  int _activeUsers = 0;
  String _connectionStatus = 'checking';
  bool _isCheckingUsername = false;
  bool _isUsernameAvailable = true;
  String _usernameCheckError = '';
  bool _isCheckingSession = true;

  Timer? _usernameCheckTimer;
  Timer? _serverStatusTimer;

  static const String serverUrl = 'http://localhost:3000';

  @override
  void initState() {
    super.initState();
    _initializeServer();
    _checkExistingSession();
    _checkServerStatus();
    _startServerStatusTimer();

    // Listen to username changes for realtime validation
    _usernameController.addListener(_onUsernameChanged);
  }

  /// Initialize and auto-start server if offline
  Future<void> _initializeServer() async {
    try {
      debugPrint('[UsernameScreen] Checking server status...');

      // For web platform, skip auto-start and just check status
      if (kIsWeb) {
        debugPrint(
          '[UsernameScreen] Web platform detected - server must be started manually',
        );
        // Just check if server is online
        final isOnline = await ServerManager.isServerOnline();
        if (mounted) {
          setState(() {
            _connectionStatus = isOnline ? 'connected' : 'disconnected';
          });
        }
        if (isOnline) {
          _checkServerStatus(); // Get user count
        }
        return;
      }

      // For desktop platforms, try auto-start
      if (mounted) {
        setState(() {
          _connectionStatus = 'starting';
        });
      }

      final status = await ServerManager.initialize();

      switch (status) {
        case ServerStatus.alreadyRunning:
          debugPrint('[UsernameScreen] ✅ Server is already running');
          if (mounted) {
            setState(() {
              _connectionStatus = 'connected';
            });
          }
          // Refresh to get active users count
          _checkServerStatus();
          break;
        case ServerStatus.started:
          debugPrint('[UsernameScreen] ✅ Server started successfully');
          if (mounted) {
            setState(() {
              _connectionStatus = 'connected';
            });
          }
          // Wait a moment for server to fully initialize
          await Future.delayed(const Duration(seconds: 2));
          // Refresh server status
          _checkServerStatus();
          break;
        case ServerStatus.failed:
          debugPrint('[UsernameScreen] ❌ Failed to start server');
          if (mounted) {
            setState(() {
              _connectionStatus = 'disconnected';
            });
          }
          break;
      }
    } catch (e) {
      debugPrint('[UsernameScreen] Error initializing server: $e');
      if (mounted) {
        setState(() {
          _connectionStatus = 'disconnected';
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _usernameFocus.dispose();
    _usernameCheckTimer?.cancel();
    _serverStatusTimer?.cancel();
    super.dispose();
  }

  /// Check for existing session when component mounts
  Future<void> _checkExistingSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUsername = prefs.getString('chatUsername');

      if (savedUsername != null && savedUsername.isNotEmpty && mounted) {
        // Auto-login with saved username
        setState(() => _isLoading = true);

        // Navigate to chat screen with saved username
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(username: savedUsername),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error checking session: $e');
    } finally {
      if (mounted) {
        setState(() => _isCheckingSession = false);
      }
    }
  }

  /// Check server status and fetch active users
  Future<void> _checkServerStatus() async {
    if (!mounted) return;

    try {
      final response = await http
          .get(Uri.parse('$serverUrl/api/server/info'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _activeUsers = data['totalConnections'] ?? 0;
            _connectionStatus = 'connected';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _connectionStatus = 'disconnected';
          _activeUsers = 0;
        });
      }
    }
  }

  /// Start timer for periodic server status check
  void _startServerStatusTimer() {
    _serverStatusTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _checkServerStatus();
    });
  }

  /// Validate username according to modern messaging app standards
  /// Requirements: 2-20 characters, alphanumeric only
  String? _validateUsername(String input) {
    final trimmed = input.trim();

    if (trimmed.isEmpty) {
      return 'Username cannot be empty';
    }

    if (trimmed.length < 2) {
      return 'Username must be at least 2 characters';
    }

    if (trimmed.length > 20) {
      return 'Username must be at most 20 characters';
    }

    // Allow lowercase letters and numbers only
    final validPattern = RegExp(r'^[a-z0-9]+$');
    if (!validPattern.hasMatch(trimmed)) {
      return 'Username can only contain lowercase letters and numbers';
    }

    return null;
  }

  /// Handle username change with auto-formatting
  void _onUsernameChanged() {
    final text = _usernameController.text;

    // Enforce lowercase and alphanumeric characters only
    final formatted = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    // Enforce max length at input level (backup to TextField maxLength)
    final limitedText = formatted.length > 20
        ? formatted.substring(0, 20)
        : formatted;

    if (text != limitedText) {
      _usernameController.value = TextEditingValue(
        text: limitedText,
        selection: TextSelection.collapsed(offset: limitedText.length),
      );
      return; // Don't proceed with validation during formatting
    }

    // Clear error when user starts typing
    if (_error.isNotEmpty) {
      setState(() => _error = '');
    }

    // Debounced username availability check with longer delay for stability
    _usernameCheckTimer?.cancel();

    // Only check if text is not empty
    if (limitedText.isEmpty) {
      setState(() {
        _isUsernameAvailable = true;
        _usernameCheckError = '';
        _isCheckingUsername = false;
      });
      return;
    }

    _usernameCheckTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted && _usernameController.text == limitedText) {
        _checkUsernameAvailability(limitedText);
      }
    });
  }

  /// Check username availability in realtime as user types
  Future<void> _checkUsernameAvailability(String username) async {
    if (!mounted) return;

    // Validate username format first
    final validationError = _validateUsername(username);
    if (validationError != null) {
      // Don't check availability if basic validation fails
      if (mounted) {
        setState(() {
          _isUsernameAvailable = false;
          _usernameCheckError = validationError;
          _isCheckingUsername = false;
        });
      }
      return;
    }

    // Don't check if already checking (prevent concurrent requests)
    if (_isCheckingUsername) return;

    if (mounted) {
      setState(() => _isCheckingUsername = true);
    }

    try {
      final response = await http
          .post(
            Uri.parse('$serverUrl/api/validate-username'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'username': username}),
          )
          .timeout(const Duration(seconds: 5));

      // Only update if still mounted and username hasn't changed
      if (mounted && _usernameController.text.trim() == username) {
        final data = json.decode(response.body);
        setState(() {
          _isUsernameAvailable = data['available'] ?? false;
          _usernameCheckError = data['available']
              ? ''
              : data['reason'] ?? 'Username already taken';
          _isCheckingUsername = false;
        });
      }
    } catch (e) {
      debugPrint('[UsernameScreen] Error checking username: $e');
      if (mounted) {
        setState(() {
          _usernameCheckError = 'Cannot reach server';
          _isUsernameAvailable = false;
          _isCheckingUsername = false;
        });
      }
    }
  }

  /// Handle continue button press
  Future<void> _handleContinue() async {
    // Validate username
    final validationError = _validateUsername(_usernameController.text);
    if (validationError != null) {
      setState(() => _error = validationError);
      _showErrorDialog('Invalid Username', validationError);
      return;
    }

    // Check if username available
    if (!_isUsernameAvailable) {
      setState(() => _error = 'Username already taken');
      _showErrorDialog(
        'Username Not Available',
        'Please choose a different username',
      );
      return;
    }

    // Format username
    final trimmedUsername = _usernameController.text.trim();

    setState(() => _isLoading = true);

    try {
      // Final check with server before proceeding
      final response = await http
          .post(
            Uri.parse('$serverUrl/api/validate-username'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'username': trimmedUsername}),
          )
          .timeout(const Duration(seconds: 8));

      final data = json.decode(response.body);

      if (response.statusCode != 200 || !data['available']) {
        setState(() {
          _error = 'Username already taken';
          _isLoading = false;
        });
        _showErrorDialog(
          'Username Not Available',
          'Please choose a different username',
        );
        return;
      }

      // Save username to SharedPreferences for auto-login
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('chatUsername', trimmedUsername);

      // Navigate to chat screen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(username: trimmedUsername),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Cannot connect to server';
        _isLoading = false;
      });
      _showErrorDialog(
        'Connection Error',
        'Please check your connection and try again',
      );
    }
  }

  /// Show error dialog
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    // Show loading screen when checking session
    if (_isCheckingSession) {
      return Scaffold(
        backgroundColor: AppColors.background(isDark),
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary(isDark)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.background(isDark),
        elevation: 0,
        actions: [
          // Theme toggle button
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                color: AppColors.textPrimary(isDark),
                size: 26,
              ),
              onPressed: themeProvider.toggleDarkMode,
              tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // App title
              Text(
                '💬 ChatHub',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary(isDark),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Real-time messaging',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary(isDark),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 60),

              // Server status indicator
              _buildServerStatus(isDark),

              const SizedBox(height: 40),

              // Username input
              Text(
                'Enter your username',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _usernameController,
                focusNode: _usernameFocus,
                enabled: !_isLoading,
                maxLength: 20,
                decoration: InputDecoration(
                  hintText: 'Username',
                  hintStyle: TextStyle(color: AppColors.textLight(isDark)),
                  filled: true,
                  fillColor: AppColors.backgroundAlt(isDark),
                  counterText: '', // Hide character counter
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border(isDark)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border(isDark)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.primary(isDark),
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.error(isDark)),
                  ),
                  suffixIcon: _isCheckingUsername
                      ? Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary(isDark),
                            ),
                          ),
                        )
                      : _usernameController.text.isNotEmpty &&
                            !_isUsernameAvailable
                      ? Icon(Icons.error, color: AppColors.error(isDark))
                      : _usernameController.text.isNotEmpty &&
                            _isUsernameAvailable
                      ? Icon(
                          Icons.check_circle,
                          color: AppColors.success(isDark),
                        )
                      : null,
                ),
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary(isDark),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleContinue(),
              ),

              if (_usernameCheckError.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _usernameCheckError,
                  style: TextStyle(
                    color: AppColors.error(isDark),
                    fontSize: 14,
                  ),
                ),
              ],

              if (_error.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _error,
                  style: TextStyle(
                    color: AppColors.error(isDark),
                    fontSize: 14,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Username requirements
              Text(
                '• 2-20 characters\n• Lowercase letters and numbers only',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary(isDark),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 32),

              // Continue button
              ElevatedButton(
                onPressed: _isLoading ? null : _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary(isDark),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  disabledBackgroundColor: AppColors.border(isDark),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Continue to Chat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build server status indicator widget
  Widget _buildServerStatus(bool isDark) {
    // Determine status display
    String statusText;
    Color statusColor;
    String? subtitleText;

    switch (_connectionStatus) {
      case 'starting':
        statusText = 'Starting Server...';
        statusColor = Colors.orange;
        subtitleText = 'Please wait';
        break;
      case 'connected':
        statusText = 'Server Online';
        statusColor = AppColors.success(isDark);
        subtitleText =
            '$_activeUsers active ${_activeUsers == 1 ? "user" : "users"}';
        break;
      case 'disconnected':
        statusText = 'Server Offline';
        statusColor = AppColors.error(isDark);
        // Different message for web vs desktop
        if (kIsWeb) {
          subtitleText = 'Run: cd server && npm start';
        } else {
          subtitleText = 'Failed to start server';
        }
        break;
      default:
        statusText = 'Checking...';
        statusColor = Colors.grey;
        subtitleText = null;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary(isDark),
                  ),
                ),
                if (subtitleText != null)
                  Text(
                    subtitleText,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary(isDark),
                    ),
                  ),
              ],
            ),
          ),
          if (_connectionStatus == 'checking' ||
              _connectionStatus == 'starting')
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary(isDark),
              ),
            ),
        ],
      ),
    );
  }
}
