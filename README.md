# 💬 WebSocket Chat App

[![GitHub](https://img.shields.io/badge/GitHub-websocket__chat__app-blue?logo=github)](https://github.com/mohammadfirmansyah/websocket_chat_app)
[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue?logo=flutter)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A modern real-time chat application built with Flutter and Socket.IO. This project demonstrates how to build a responsive and elegant chat interface with modern features like typing indicators, online users list, and theme switching capabilities.

## ✨ Key Features

- **Real-Time Messaging**: Instant message delivery using Socket.IO with WebSocket
- **Auto-Start Server**: Automatic server detection and startup when app launches
- **Username Validation**: Real-time username validation with availability checking
- **Avatar System**: Unique colored avatars with user initials
- **Typing Indicators**: Animated dots when users are typing
- **Online Users**: List of currently online users with host indicator
- **Theme Switching**: Support for light and dark mode with orange accent theme (available on both login and chat screens)
- **System Messages**: Automatic notifications for join, leave, and host changes
- **Message Persistence**: Chat history saved using SharedPreferences
- **Responsive Design**: Adaptive UI for various screen sizes with WhatsApp-style chat bubbles
- **Auto-login**: Session management for automatic login
- **Host Management**: Host tracking and automatic host transfer
- **Username Collision Detection**: Automatic logout when username is already in use

## 📱 Screenshots

```
┌────────────────────────────────────────┐
│                                        │
│           💬 ChatHub                   │
│        Real-time messaging             │
│                                        │
│  🟢 Server Online                      │
│     2 active users                     │
│                                        │
│  Username: [mohfirman___]              │
│  • 2-20 characters                     │
│  • Lowercase letters & numbers only    │
│                                        │
│  [Continue to Chat]                    │
│                                        │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│  ← ChatHub              👥 🌙  2 online│
│                                        │
│    System: alice joined the chat       │
│                                        │
│  👤 alice                              │
│     │ Hello everyone!                  │
│     └ 10:30                            │
│                                        │
│                 Hi alice! Welcome! 🎉 │
│                                 10:31 │
│                                        │
│  alice is typing •••                   │
│                                        │
│  [Type a message...]              [🔵] │
│                                        │
└────────────────────────────────────────┘
```

## 🛠️ Technologies Used

### Frontend (Flutter)
- **Flutter** - v3.9.2 - Cross-platform mobile framework
- **Dart** - v3.9.2 - Programming language
- **Socket.IO Client** - v3.0.2 - Real-time bidirectional communication
- **Provider** - v6.1.2 - State management solution
- **SharedPreferences** - v2.3.3 - Local data persistence
- **HTTP** - v1.2.2 - REST API calls for username validation
- **Flutter Animate** - v4.5.0 - Smooth UI animations

### Backend (Node.js)
- **Node.js** - v18+ - Runtime environment
- **Express.js** - v4.21.2 - Web framework
- **Socket.IO** - v4.8.1 - WebSocket server
- **CORS** - v2.8.5 - Cross-origin resource sharing
- **Chart.js** - v4.4.0 - Data visualization (CDN)

## 📂 Project Structure

```
websocket_chat_app/
├── lib/                              # Flutter application source code
│   ├── main.dart                     # Application entry point
│   ├── models/
│   │   └── chat_message.dart         # Chat message data model
│   ├── providers/
│   │   └── theme_provider.dart       # Theme management provider
│   ├── screens/
│   │   ├── username_screen.dart      # Username input screen
│   │   └── chat_screen.dart          # Main chat interface
│   └── utils/
│       ├── colors.dart                # Color scheme for light & dark theme
│       └── avatar_utils.dart          # Utility functions for avatars
├── server/                            # Node.js Socket.IO backend server
│   ├── index.js                       # Server implementation with dashboard
│   ├── package.json                   # Server dependencies
│   ├── README.md                      # Server API documentation
│   └── SERVER_STARTUP.md              # Quick start guide
├── test/
│   └── widget_test.dart               # Unit tests for models and utils
├── pubspec.yaml                       # Flutter dependencies and metadata
└── README.md                          # Project documentation
```

## 🚀 Setup & Installation

Before you begin, make sure you have the following installed:
- Flutter SDK >= 3.9.2
- Dart SDK >= 3.9.2
- Node.js >= 18.0 (for backend server)
- npm or yarn

### Backend Server Setup

1. **Navigate to server directory:**
   ```bash
   cd server
   ```

2. **Install server dependencies:**
   ```bash
   npm install
   ```

3. **Start the server:**
   ```bash
   npm start
   ```

   Server will start on port **3000** (or next available port).

4. **Access Dashboard:**
   Open browser: `http://localhost:3000`

   You'll see a beautiful dashboard with:
   - Real-time statistics (connected users, messages, host)
   - Live activity charts
   - Connected users list
   - Host history timeline
   - Server logs (real-time)

**Server Documentation:** See [server/README.md](server/README.md) for complete API documentation.

### Flutter App Setup

Follow these steps to get your development environment running:

### 1. Clone Repository

```bash
git clone https://github.com/mohammadfirmansyah/websocket_chat_app.git
cd websocket_chat_app
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Run Flutter App

**Good News:** The app now features **automatic server startup**! 🎉

When you launch the app, it will:
- ✅ Check if server is running
- ✅ Automatically start server if offline
- ✅ Display real-time server status
- ✅ Connect when server is ready

**No manual server startup needed for desktop platforms!**

For detailed information about auto-start feature, see [SERVER_AUTO_START.md](SERVER_AUTO_START.md).

**Important for Physical Devices:** The Flutter app connects to `http://localhost:3000` by default (works for desktop/simulator). 

For **physical devices** (Android/iOS), update server URL to use your computer's IP address:
- Edit `lib/utils/server_manager.dart` (line 11)
- Edit `lib/screens/username_screen.dart` (line 40)
- Edit `lib/screens/chat_screen.dart` (line 41)

```dart
// For physical device, replace localhost with your computer's IP
static const String serverUrl = 'http://192.168.1.100:3000';
```

Find your IP address:
```bash
# Windows
ipconfig

# macOS/Linux
ifconfig
```

**Note:** Auto-start server only works on desktop platforms (Windows, macOS, Linux). For mobile devices, you must run the server manually on your computer.

## 💻 Usage / How to Run

### Run on Web

```bash
flutter run -d chrome
```

### Run on Android

```bash
flutter run -d android
```

### Run on iOS

```bash
flutter run -d ios
```

### Run on Desktop (Windows/macOS/Linux)

```bash
# Windows
flutter run -d windows

# macOS
flutter run -d macos

# Linux
flutter run -d linux
```

## 📝 Important Code Explanations

### Automatic Server Startup

The app automatically detects and starts the server when offline:

```dart
// In username_screen.dart
Future<void> _initializeServer() async {
  // Check server status and auto-start if needed
  final status = await ServerManager.initialize();
  
  switch (status) {
    case ServerStatus.alreadyRunning:
      setState(() => _connectionStatus = 'connected');
      break;
    case ServerStatus.started:
      setState(() => _connectionStatus = 'connected');
      break;
    case ServerStatus.failed:
      setState(() => _connectionStatus = 'disconnected');
      break;
  }
}
```

The `ServerManager` utility handles server lifecycle:
- Checks if server is online (`isServerOnline()`)
- Starts server process if offline (`startServer()`)
- Works across platforms (Windows, macOS, Linux)

See [SERVER_AUTO_START.md](SERVER_AUTO_START.md) for complete documentation.

### Real-Time Communication with Socket.IO

```dart
// Initialize socket connection
_socket = io.io(
  serverUrl,
  io.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build(),
);

_socket.connect();

// Listen for incoming messages
_socket.on('chatMessage', (data) {
  final message = ChatMessage.fromJson(data);
  setState(() {
    _messages.add(message);
  });
});

// Emit message to server
_socket.emit('chatMessage', messageData.toJson());
```

This design pattern enables efficient real-time communication between client and server, with automatic reconnection handling and message deduplication.

### Username Validation with Debouncing

```dart
// Debounced username availability check
_usernameCheckTimer?.cancel();
_usernameCheckTimer = Timer(const Duration(milliseconds: 500), () {
  _checkUsernameAvailability(formatted);
});
```

The debouncing implementation prevents excessive API calls while users are typing, improving performance and reducing server load.

### Avatar Color Generation

```dart
Color getColorForUser(String username) {
  int hash = 0;
  for (int i = 0; i < username.length; i++) {
    hash = username.codeUnitAt(i) + ((hash << 5) - hash);
  }
  final colorIndex = hash.abs() % colorPalette.length;
  return colorPalette[colorIndex];
}
```

This function generates consistent colors for each username using a hash function, ensuring every user has a unique and memorable avatar color.

### Message Persistence

```dart
// Save messages to local storage
final prefs = await SharedPreferences.getInstance();
final messagesJson = json.encode(messages.map((m) => m.toJson()).toList());
await prefs.setString('chatMessages_$username', messagesJson);

// Load messages on app start
final messagesJson = prefs.getString('chatMessages_$username');
if (messagesJson != null) {
  final List<dynamic> decoded = json.decode(messagesJson);
  _messages = decoded.map((m) => ChatMessage.fromJson(m)).toList();
}
```

Messages are stored locally to provide a seamless experience even after app restarts.

## 📖 Learning Outcomes

This project demonstrates various important concepts in Flutter development:

- ✅ **WebSocket Communication**: Using Socket.IO for real-time messaging
- ✅ **State Management**: Provider pattern for theme and app state
- ✅ **Navigation**: MaterialPageRoute for screen navigation
- ✅ **Local Storage**: SharedPreferences for data persistence
- ✅ **HTTP Requests**: REST API calls with error handling
- ✅ **Animations**: AnimationController for typing indicators
- ✅ **Responsive UI**: MediaQuery and adaptive layouts
- ✅ **Custom Widgets**: Reusable components and widget composition
- ✅ **Theme System**: Dynamic theming with light/dark mode
- ✅ **Form Validation**: Real-time input validation and error handling
- ✅ **Async Programming**: Future, async/await, and Timer management
- ✅ **Lifecycle Management**: Proper resource cleanup in dispose()

## 🔧 Additional Configuration

### Changing Theme Colors

To change the color scheme, edit the `lib/utils/colors.dart` file:

```dart
// Light theme primary color
static const Color primary = Color(0xFFFF8C42); // Change hex color here

// Dark theme primary color
static const Color primary = Color(0xFFFF9F5A); // Change for dark mode
```

### Changing Avatar Colors

Edit the color palette in `lib/utils/avatar_utils.dart`:

```dart
const List<Color> colorPalette = [
  Color(0xFFFF6B6B), // Red - change or add colors
  Color(0xFF4ECDC4), // Turquoise
  // ... add more colors
];
```

## 🐛 Troubleshooting

### Server Connection Issues

**Problem**: "Cannot connect to server"

**Solution**:
1. Make sure the backend server is running at `http://localhost:3000`
2. Check firewall settings
3. If running on a physical device, use your computer's IP address instead of localhost
4. Update `serverUrl` in `username_screen.dart` and `chat_screen.dart`

### Build Errors

**Problem**: Dependency conflicts or build failures

**Solution**:
```bash
# Clean project
flutter clean

# Get dependencies
flutter pub get

# Run pub upgrade
flutter pub upgrade
```

### WebSocket Connection Timeout

**Problem**: Socket does not connect after some time

**Solution**: The server might be down or restarted. Restart the backend server and refresh the application.

## 🤝 Contributing

We welcome contributions! Here's how you can contribute:

1. Fork this repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License. See the **[LICENSE](LICENSE)** file for details.

## 👨‍💻 Developer

- **Mohammad Firman Syah**
- **Project Link:** [https://github.com/mohammadfirmansyah/websocket_chat_app](https://github.com/mohammadfirmansyah/websocket_chat_app)

---

**Note**: For production use, consider adding:
- End-to-end encryption for messages
- Image and file sharing
- Message reactions and replies
- Push notifications
- User authentication with JWT
- Message search functionality
- Group chat support
- Message delivery status (sent, delivered, read)
