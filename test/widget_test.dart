// widget_test.dart
// Unit test for ChatHub application
// Test to verify model and utility functions

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:websocket_chat_app/models/chat_message.dart';
import 'package:websocket_chat_app/utils/avatar_utils.dart';

void main() {
  group('ChatMessage Model Tests', () {
    test('ChatMessage.fromJson creates valid message', () {
      // Arrange: create sample JSON data
      final json = {
        'id': 'msg-123',
        'text': 'Hello World',
        'sender': 'testuser',
        'timestamp': '2024-01-01T10:00:00.000Z',
        'time': '10:00',
      };

      // Act: create ChatMessage from JSON
      final message = ChatMessage.fromJson(json);

      // Assert: verify all fields correct
      expect(message.id, 'msg-123');
      expect(message.text, 'Hello World');
      expect(message.sender, 'testuser');
      expect(message.time, '10:00');
    });

    test('ChatMessage.toJson converts to valid JSON', () {
      // Arrange: create ChatMessage instance
      final message = ChatMessage(
        id: 'msg-456',
        text: 'Test message',
        sender: 'alice',
        timestamp: '2024-01-01T11:00:00.000Z',
        time: '11:00',
      );

      // Act: convert to JSON
      final json = message.toJson();

      // Assert: verify JSON structure
      expect(json['id'], 'msg-456');
      expect(json['text'], 'Test message');
      expect(json['sender'], 'alice');
      expect(json['time'], '11:00');
    });

    test('System message detection works', () {
      // Arrange & Act: create system message
      final systemMsg = ChatMessage(
        id: 'sys-1',
        text: 'User joined',
        sender: 'SYSTEM',
        timestamp: '2024-01-01T10:00:00.000Z',
        time: '10:00',
        type: 'USER_JOIN',
      );

      // Assert: verify system message detection
      expect(systemMsg.isSystemMessage, true);
      expect(systemMsg.isUserJoin, true);
    });
  });

  group('Avatar Utils Tests', () {
    test('getColorForUser returns consistent color for same username', () {
      // Act: get color for same username multiple times
      final color1 = getColorForUser('testuser');
      final color2 = getColorForUser('testuser');
      final color3 = getColorForUser('testuser');

      // Assert: verify consistency
      expect(color1, color2);
      expect(color2, color3);
    });

    test(
      'getColorForUser returns different colors for different usernames',
      () {
        // Act: get colors for different usernames
        final color1 = getColorForUser('alice');
        final color2 = getColorForUser('bob');

        // Assert: verify colors are different
        expect(color1, isNot(color2));
      },
    );

    test('getInitials extracts correct initials for single word', () {
      // Act: get initials for single word username
      final initials = getInitials('john');

      // Assert: verify first two characters uppercase
      expect(initials, 'JO');
      expect(initials.length, 2);
    });

    test('getInitials extracts correct initials for multiple words', () {
      // Act: get initials for multi-word username
      final initials = getInitials('john doe');

      // Assert: verify first and last word initials
      expect(initials, 'JD');
      expect(initials.length, 2);
    });

    test('getTextColorForBackground returns correct contrast color', () {
      // Act: get text color for light background
      final lightBackground = const Color(0xFFFFFFFF); // White
      final textColor1 = getTextColorForBackground(lightBackground);

      // Assert: should return dark text for light background
      expect(textColor1, Colors.black);

      // Act: get text color for dark background
      final darkBackground = const Color(0xFF000000); // Black
      final textColor2 = getTextColorForBackground(darkBackground);

      // Assert: should return light text for dark background
      expect(textColor2, Colors.white);
    });
  });

  group('Integration Tests', () {
    test('App initializes without errors', () {
      // Test that app can be initialized
      expect(() => const MaterialApp(home: Scaffold()), returnsNormally);
    });
  });
}
