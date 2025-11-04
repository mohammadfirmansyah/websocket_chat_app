// chat_message.dart
// Model for chat message data structure
// Represents single message in chat with all necessary metadata

class ChatMessage {
  final String id;
  final String text;
  final String sender;
  final String timestamp;
  final String time;
  final String?
  type; // null for regular message, or 'USER_JOIN', 'USER_LEAVE', 'SYSTEM'

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    required this.time,
    this.type,
  });

  /// Create ChatMessage from JSON data received from server
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      sender: json['sender'] ?? '',
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
      time: json['time'] ?? _formatTime(DateTime.now()),
      type: json['type'],
    );
  }

  /// Convert ChatMessage to JSON for storage or transmission
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'sender': sender,
      'timestamp': timestamp,
      'time': time,
      if (type != null) 'type': type,
    };
  }

  /// Helper to format time to readable string
  static String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Check if this message is a system message
  bool get isSystemMessage => type != null && sender == 'SYSTEM';

  /// Check if this message is a join notification
  bool get isUserJoin => type == 'USER_JOIN';

  /// Check if this message is a leave notification
  bool get isUserLeave => type == 'USER_LEAVE';

  @override
  String toString() {
    return 'ChatMessage(id: $id, sender: $sender, text: $text, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
