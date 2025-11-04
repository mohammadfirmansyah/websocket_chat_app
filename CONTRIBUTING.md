# Contributing to WebSocket Chat App

Thank you for considering contributing to this project! This document provides guidelines for contributing to the WebSocket Chat App.

## 🤝 How to Contribute

### Reporting Bugs

If you find a bug, please create an issue with:
- Clear description of the problem
- Steps to reproduce
- Expected vs actual behavior
- Flutter version and platform (Web, Windows, macOS, Linux)
- Server logs if applicable

### Suggesting Features

Feature requests are welcome! Please include:
- Clear description of the feature
- Use case and benefits
- Any implementation ideas (optional)

### Code Contributions

1. **Fork the Repository**
   ```bash
   git clone https://github.com/mohammadfirmansyah/websocket_chat_app.git
   cd websocket_chat_app
   ```

2. **Create a Feature Branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make Your Changes**
   - Follow existing code style
   - Write clear, descriptive comments
   - Test your changes thoroughly

4. **Commit Your Changes**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

5. **Push to Your Fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create a Pull Request**
   - Go to the original repository
   - Click "New Pull Request"
   - Select your branch
   - Describe your changes clearly

## 📝 Code Style Guidelines

### Dart/Flutter Code

- Use **English** for all code comments
- Follow official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Add comments explaining complex logic
- Maximum line length: 80-100 characters

**Example:**
```dart
// Initialize socket connection with proper error handling
// This ensures reliable real-time communication
void _connectToSocket() {
  _socket = io.io(
    serverUrl,
    io.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .build(),
  );
}
```

### JavaScript/Node.js Code (Server)

- Use **English** for all comments
- Follow [Airbnb JavaScript Style Guide](https://github.com/airbnb/javascript)
- Use async/await instead of callbacks
- Handle errors properly
- Use descriptive variable names

**Example:**
```javascript
// Broadcast message to all connected clients except sender
// This prevents duplicate messages in sender's chat
socket.broadcast.emit('chatMessage', messageData);
```

### Comment Style

Write tutorial-style comments that explain:
- **What** the code does
- **Why** it's needed
- **How** it works (for complex logic)

**Good:**
```dart
// Store messages in SharedPreferences for persistence
// This allows users to see history after app restart
await prefs.setString('chatMessages', json.encode(messages));
```

**Bad:**
```dart
// Save messages
await prefs.setString('chatMessages', json.encode(messages));
```

## 🧪 Testing

### Before Submitting PR

1. **Run Flutter Analyze**
   ```bash
   flutter analyze
   ```
   Fix any errors or warnings.

2. **Test on Multiple Platforms**
   - Web (Chrome)
   - Desktop (Windows/macOS/Linux)
   - Ensure server auto-start works on desktop

3. **Test Key Features**
   - Username validation (2-20 chars, alphanumeric)
   - Real-time messaging
   - Typing indicators
   - Online users list
   - Theme switching
   - Auto-login
   - Server status detection

4. **Manual Server Testing**
   ```bash
   cd server
   npm test  # If tests exist
   npm start # Verify server starts correctly
   ```

### Writing Tests

If adding new features, consider adding tests:

**Flutter Widget Tests:**
```dart
testWidgets('Username input validates correctly', (tester) async {
  // Test implementation
});
```

**Server Unit Tests:**
```javascript
describe('Username Validation', () => {
  it('should reject username with special characters', () => {
    // Test implementation
  });
});
```

## 📋 Commit Message Guidelines

Follow [Conventional Commits](https://www.conventionalcommits.org/):

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, no logic change)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### Examples

**Feature:**
```
feat(chat): add message reactions feature

- Add emoji picker UI
- Implement reaction storage
- Broadcast reactions via socket.io
```

**Bug Fix:**
```
fix(username): prevent duplicate usernames

- Check username availability before allowing join
- Force logout on username collision
- Add error dialog for better UX
```

**Documentation:**
```
docs: update README with deployment instructions

- Add Heroku deployment guide
- Include environment variables section
- Update screenshots
```

## 🔧 Development Setup

### Prerequisites
- Flutter SDK (>= 3.9.2)
- Dart SDK (>= 3.9.2)
- Node.js (>= 18.0)
- npm or yarn

### Initial Setup

1. **Clone and Install**
   ```bash
   git clone https://github.com/mohammadfirmansyah/websocket_chat_app.git
   cd websocket_chat_app
   flutter pub get
   cd server
   npm install
   ```

2. **Run Development Server**
   ```bash
   # Terminal 1 - Server
   cd server
   npm start

   # Terminal 2 - Flutter Web
   flutter run -d chrome

   # OR for Desktop (auto-starts server)
   flutter run -d windows
   ```

3. **Enable Hot Reload**
   - Flutter: Press `r` in terminal
   - Server: Uses nodemon (auto-reloads on file changes)

## 🎨 UI/UX Guidelines

### Design Principles
- **Modern & Clean**: Follow Material Design guidelines
- **Responsive**: Work on all screen sizes
- **Accessible**: Support light and dark themes
- **Intuitive**: Self-explanatory UI elements

### Color Scheme
- Primary: Orange (`#FF9800`)
- Success: Green (`#4CAF50`)
- Error: Red (`#F44336`)
- Background Light: White (`#FFFFFF`)
- Background Dark: Dark Gray (`#121212`)

### Chat Bubble Design
- WhatsApp-style layout
- Max width: 70% of screen
- Rounded corners with one sharp corner
- Avatar for received messages (top-left)
- Timestamp at bottom-right

## 📁 Project Structure

```
websocket_chat_app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/
│   │   └── chat_message.dart     # Message data model
│   ├── providers/
│   │   └── theme_provider.dart   # Theme state management
│   ├── screens/
│   │   ├── username_screen.dart  # Login screen
│   │   └── chat_screen.dart      # Main chat interface
│   └── utils/
│       ├── colors.dart           # Color constants
│       ├── avatar_utils.dart     # Avatar generation
│       └── server_manager.dart   # Server lifecycle management
├── server/
│   ├── index.js                  # Socket.IO server
│   ├── package.json              # Server dependencies
│   └── README.md                 # Server documentation
├── test/
│   └── widget_test.dart          # Flutter tests
└── README.md                     # Main documentation
```

## 🐛 Common Issues

### Server Won't Start on Desktop
- Check if port 3000 is in use
- Verify Node.js is in system PATH
- Ensure `node_modules` exists in `server/`

### Web Platform Shows "Server Offline"
- Start server manually: `cd server && npm start`
- Check browser console for errors
- Verify `http://localhost:3000` is accessible

### Username Validation Not Working
- Ensure server is running
- Wait 800ms after typing (debounced)
- Check network tab for API calls

## 📞 Getting Help

- **Issues**: Create a GitHub issue
- **Discussions**: Use GitHub Discussions for questions
- **Email**: Contact maintainer directly

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors will be recognized in:
- README.md Contributors section
- Release notes for significant contributions
- GitHub contributors page

---

**Thank you for contributing to make this project better!** 🚀
