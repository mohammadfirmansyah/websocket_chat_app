// chat_screen.dart
// Main chat interface with modern UI, avatars, and real-time messaging
// Features: avatars with messages, online users, disconnect notifications, typing indicators
// Displays messages with user avatars, timestamps, and username in modern chat format

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'dart:convert';
import 'dart:async';
import '../providers/theme_provider.dart';
import '../models/chat_message.dart';
import '../utils/colors.dart';
import '../utils/avatar_utils.dart';
import 'username_screen.dart';

class ChatScreen extends StatefulWidget {
  final String username;

  const ChatScreen({Key? key, required this.username}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocus = FocusNode();

  List<ChatMessage> _messages = [];
  List<String> _onlineUsers = [];
  String? _currentHost;
  String? _typingUser;
  bool _isLoadingMessages = true;
  bool _isUserScrolledUp = false;
  bool _showScrollToBottomButton = false;

  late io.Socket _socket;
  Timer? _typingTimer;

  // Animations
  late AnimationController _dot1Controller;
  late AnimationController _dot2Controller;
  late AnimationController _dot3Controller;

  static const String serverUrl = 'http://localhost:3000';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadMessagesFromStorage();
    _connectToSocket();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocus.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _dot1Controller.dispose();
    _dot2Controller.dispose();
    _dot3Controller.dispose();
    _socket.dispose();
    super.dispose();
  }

  /// Initialize typing indicator animations
  void _initializeAnimations() {
    _dot1Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _dot2Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _dot3Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  /// Start typing indicator animation
  void _startTypingAnimation() {
    _dot1Controller.repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _dot2Controller.repeat(reverse: true);
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _dot3Controller.repeat(reverse: true);
    });
  }

  /// Stop typing indicator animation
  void _stopTypingAnimation() {
    _dot1Controller.stop();
    _dot2Controller.stop();
    _dot3Controller.stop();
    _dot1Controller.reset();
    _dot2Controller.reset();
    _dot3Controller.reset();
  }

  /// Load messages from SharedPreferences when component mounts
  Future<void> _loadMessagesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = prefs.getString('chatMessages_${widget.username}');

      if (messagesJson != null) {
        final List<dynamic> decoded = json.decode(messagesJson);
        setState(() {
          _messages = decoded.map((m) => ChatMessage.fromJson(m)).toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading messages from storage: $e');
    } finally {
      setState(() => _isLoadingMessages = false);
    }
  }

  /// Save messages to SharedPreferences
  Future<void> _saveMessagesToStorage(List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = json.encode(
        messages.map((m) => m.toJson()).toList(),
      );
      await prefs.setString('chatMessages_${widget.username}', messagesJson);
    } catch (e) {
      debugPrint('Error saving messages to storage: $e');
    }
  }

  /// Connect to Socket.IO server and setup listeners
  void _connectToSocket() {
    _socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket.connect();

    // Emit userJoined event when connected
    _socket.onConnect((_) {
      debugPrint('Connected to socket server');
      _socket.emit('userJoined', {'username': widget.username});
    });

    // Listen for chat history (received when user joins)
    _socket.on('chatHistory', (data) {
      if (data != null && data['messages'] != null) {
        final List<dynamic> messagesData = data['messages'];
        setState(() {
          _messages = messagesData.map((m) => ChatMessage.fromJson(m)).toList();
          _currentHost = data['host'];
          _isLoadingMessages = false;
        });
        _saveMessagesToStorage(_messages);
        _scrollToBottom();
      }
    });

    // Listen for incoming messages with deduplication
    _socket.on('chatMessage', (data) {
      final message = ChatMessage.fromJson(data);

      // Prevent duplicate messages
      setState(() {
        final isDuplicate = _messages.any((m) => m.id == message.id);
        if (!isDuplicate) {
          _messages.add(message);
          _saveMessagesToStorage(_messages);
        }
      });

      if (!_isUserScrolledUp) {
        _scrollToBottom();
      }
    });

    // Listen for user join notifications
    _socket.on('userJoined', (data) {
      if (data['username'] != widget.username) {
        final systemMsg = ChatMessage(
          id: 'system-${DateTime.now().millisecondsSinceEpoch}',
          text: '${data['username']} joined the chat',
          timestamp: DateTime.now().toIso8601String(),
          time: _formatTime(DateTime.now()),
          sender: 'SYSTEM',
          type: 'USER_JOIN',
        );

        setState(() {
          _messages.add(systemMsg);
          if (!_onlineUsers.contains(data['username'])) {
            _onlineUsers.add(data['username']);
          }
        });
      }
    });

    // Listen for user leave notifications
    _socket.on('userLeft', (data) {
      final systemMsg = ChatMessage(
        id: 'system-${DateTime.now().millisecondsSinceEpoch}',
        text: '${data['username']} left the chat',
        timestamp: DateTime.now().toIso8601String(),
        time: _formatTime(DateTime.now()),
        sender: 'SYSTEM',
        type: 'USER_LEAVE',
      );

      setState(() {
        _messages.add(systemMsg);
        _onlineUsers.remove(data['username']);
      });
    });

    // Listen for typing indicator
    _socket.on('userTyping', (data) {
      if (data['username'] != widget.username) {
        setState(() {
          if (data['isTyping']) {
            _typingUser = data['username'];
            _startTypingAnimation();

            // Fallback timer to clear indicator if stop event missed
            Future.delayed(const Duration(seconds: 3), () {
              if (_typingUser == data['username']) {
                setState(() {
                  _typingUser = null;
                  _stopTypingAnimation();
                });
              }
            });
          } else if (_typingUser == data['username']) {
            _typingUser = null;
            _stopTypingAnimation();
          }
        });
      }
    });

    // Listen for online users update
    _socket.on('onlineUsers', (users) {
      setState(() {
        _onlineUsers = List<String>.from(users);
      });
    });

    // Listen for host change notifications
    _socket.on('hostChanged', (data) {
      setState(() {
        _currentHost = data['host'];
      });

      final systemMsg = ChatMessage(
        id: 'system-${DateTime.now().millisecondsSinceEpoch}',
        text: '${data['host']} is now the host',
        timestamp: data['timestamp'],
        time: _formatTime(DateTime.parse(data['timestamp'])),
        sender: 'SYSTEM',
        type: 'SYSTEM',
      );

      setState(() {
        _messages.add(systemMsg);
      });
    });

    // Listen for no host event - clear chat history when no host remains
    _socket.on('noHost', (_) async {
      setState(() {
        _currentHost = null;
      });

      // Clear storage when no host
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('chatMessages_${widget.username}');
      } catch (e) {
        debugPrint('Error clearing messages from storage: $e');
      }

      final systemMsg = ChatMessage(
        id: 'system-${DateTime.now().millisecondsSinceEpoch}',
        text: 'Host has left. Chat history cleared.',
        timestamp: DateTime.now().toIso8601String(),
        time: _formatTime(DateTime.now()),
        sender: 'SYSTEM',
        type: 'SYSTEM',
      );

      setState(() {
        _messages = [systemMsg];
      });
    });

    // Listen for username taken event - Force logout
    _socket.on('usernameTaken', (_) async {
      debugPrint('[ERROR] Username already in use - forcing logout');

      // Disconnect socket immediately
      _socket.disconnect();
      _socket.dispose();

      // Clear saved username
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('chatUsername');
      await prefs.remove('chatMessages_${widget.username}');

      if (mounted) {
        // Show error dialog then force back to login
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Username Already In Use'),
            content: const Text(
              'This username is currently being used by another session. You have been logged out.\n\nPlease choose a different username.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const UsernameScreen(),
                    ),
                    (route) => false,
                  );
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });

    _socket.onDisconnect((_) {
      debugPrint('Disconnected from socket server');
    });
  }

  /// Handle scroll events to detect if user scrolled up
  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      final isScrolledUp = currentScroll < maxScroll - 100;

      if (isScrolledUp != _isUserScrolledUp) {
        setState(() {
          _isUserScrolledUp = isScrolledUp;
          _showScrollToBottomButton = isScrolledUp;
        });
      }
    }
  }

  /// Scroll to bottom of message list
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  /// Send message to server
  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final timestamp = DateTime.now().toIso8601String();
    final messageData = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}-${widget.username}',
      text: text,
      sender: widget.username,
      timestamp: timestamp,
      time: _formatTime(DateTime.now()),
    );

    // Add message to local state immediately (optimistic update)
    setState(() {
      _messages.add(messageData);
      _saveMessagesToStorage(_messages);
    });

    // Emit to server for broadcasting to other users
    _socket.emit('chatMessage', messageData.toJson());
    _messageController.clear();

    // Clear typing timeout karena we are sending message
    _typingTimer?.cancel();
    _socket.emit('userTyping', {
      'username': widget.username,
      'isTyping': false,
    });

    _scrollToBottom();
  }

  /// Handle typing indicator
  void _handleTyping(String text) {
    // Emit typing indicator
    _socket.emit('userTyping', {'username': widget.username, 'isTyping': true});

    // Reset typing timeout
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      _socket.emit('userTyping', {
        'username': widget.username,
        'isTyping': false,
      });
    });
  }

  /// Handle disconnect/logout - properly cleanup and navigate back
  Future<void> _handleDisconnect() async {
    try {
      // Emit user left event to server
      _socket.emit('userLeft', {'username': widget.username});

      // Wait for server to process
      await Future.delayed(const Duration(milliseconds: 200));

      // Disconnect socket first
      _socket.disconnect();
      _socket.dispose();

      // Clear saved messages for this user
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('chatMessages_${widget.username}');

      // Clear saved username (logout session)
      await prefs.remove('chatUsername');

      // Navigate back to username screen
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const UsernameScreen()),
          (route) => false, // Remove all previous routes
        );
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
      // Force logout even if error occurs
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const UsernameScreen()),
          (route) => false,
        );
      }
    }
  }

  /// Format DateTime to readable time string
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Show online users bottom sheet
  void _showOnlineUsers(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Online Users (${_onlineUsers.length})',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 16),
              for (var user in _onlineUsers)
                Builder(
                  builder: (context) {
                    final isHost = user == _currentHost;
                    final avatarColor = getColorForUser(user);
                    final initials = getInitials(user);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundAlt(isDark),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isHost
                              ? AppColors.primary(isDark)
                              : AppColors.border(isDark),
                          width: isHost ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: avatarColor,
                            child: Text(
                              initials,
                              style: TextStyle(
                                color: getTextColorForBackground(avatarColor),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary(isDark),
                                  ),
                                ),
                                if (isHost)
                                  Text(
                                    '👑 Host',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.primary(isDark),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.success(isDark),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: AppColors.background(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.background(isDark),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.logout, color: AppColors.error(isDark)),
          onPressed: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: Text(
                  'Logout',
                  style: TextStyle(color: AppColors.textPrimary(isDark)),
                ),
                content: Text(
                  'Are you sure you want to logout and leave the chat?',
                  style: TextStyle(color: AppColors.textSecondary(isDark)),
                ),
                backgroundColor: AppColors.background(isDark),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textSecondary(isDark)),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error(isDark),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      Navigator.pop(context); // Close dialog
                      await _handleDisconnect(); // Logout
                    },
                    child: const Text('Logout'),
                  ),
                ],
              ),
            );
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ChatHub',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary(isDark),
              ),
            ),
            Text(
              '${_onlineUsers.length} online',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary(isDark),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.people, color: AppColors.textPrimary(isDark)),
            onPressed: () => _showOnlineUsers(isDark),
          ),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: AppColors.textPrimary(isDark),
            ),
            onPressed: themeProvider.toggleDarkMode,
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _isLoadingMessages
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary(isDark),
                    ),
                  )
                : _messages.isEmpty
                ? Center(
                    child: Text(
                      'No messages yet. Start chatting!',
                      style: TextStyle(
                        color: AppColors.textSecondary(isDark),
                        fontSize: 15,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _buildMessageBubble(message, isDark);
                    },
                  ),
          ),

          // Typing indicator
          if (_typingUser != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    '$_typingUser is typing',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary(isDark),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedBuilder(
                    animation: _dot1Controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: 0.3 + (_dot1Controller.value * 0.7),
                        child: Text(
                          '•',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.primary(isDark),
                          ),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _dot2Controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: 0.3 + (_dot2Controller.value * 0.7),
                        child: Text(
                          '•',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.primary(isDark),
                          ),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _dot3Controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: 0.3 + (_dot3Controller.value * 0.7),
                        child: Text(
                          '•',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.primary(isDark),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

          // Message input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt(isDark),
              border: Border(top: BorderSide(color: AppColors.border(isDark))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      focusNode: _messageFocus,
                      onChanged: _handleTyping,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          color: AppColors.textLight(isDark),
                        ),
                        filled: true,
                        fillColor: AppColors.background(isDark),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary(isDark),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary(isDark),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _showScrollToBottomButton
          ? FloatingActionButton.small(
              onPressed: () {
                setState(() {
                  _isUserScrolledUp = false;
                  _showScrollToBottomButton = false;
                });
                _scrollToBottom();
              },
              backgroundColor: AppColors.primary(isDark),
              child: const Icon(Icons.arrow_downward, color: Colors.white),
            )
          : null,
    );
  }

  /// Build message bubble widget
  Widget _buildMessageBubble(ChatMessage message, bool isDark) {
    // System message styling
    if (message.isSystemMessage) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(isDark)),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    // Regular message styling
    final isSentByMe = message.sender == widget.username;
    final avatarColor = getColorForUser(message.sender);
    final initials = getInitials(message.sender);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: Row(
        mainAxisAlignment: isSentByMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: isSentByMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (!isSentByMe) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: avatarColor,
              child: Text(
                initials,
                style: TextStyle(
                  color: getTextColorForBackground(avatarColor),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isSentByMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isSentByMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text(
                      message.sender,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: avatarColor,
                      ),
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSentByMe
                        ? AppColors.sentMessage(isDark)
                        : AppColors.receivedMessage(isDark),
                    borderRadius: BorderRadius.only(
                      topLeft: isSentByMe
                          ? const Radius.circular(18)
                          : const Radius.circular(4),
                      topRight: const Radius.circular(18),
                      bottomLeft: const Radius.circular(18),
                      bottomRight: isSentByMe
                          ? const Radius.circular(4)
                          : const Radius.circular(18),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          message.text,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: isSentByMe
                                ? AppColors.sentMessageText(isDark)
                                : AppColors.receivedMessageText(isDark),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Text(
                          message.time,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSentByMe
                                ? AppColors.sentMessageText(
                                    isDark,
                                  ).withValues(alpha: 0.6)
                                : AppColors.receivedMessageText(
                                    isDark,
                                  ).withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isSentByMe) const SizedBox(width: 8),
          if (!isSentByMe) const SizedBox(width: 50),
        ],
      ),
    );
  }
}
