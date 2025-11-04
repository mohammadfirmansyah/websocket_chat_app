# WebSocket Chat App - v1.0.0 Release 🚀

A modern, feature-rich real-time chat application built with **Flutter** and **Socket.IO**. This project demonstrates professional-grade real-time messaging with elegant UI design, comprehensive error handling, and cross-platform support.

## ✨ What's New

### 🎯 Core Features
- **Real-Time Messaging**: Instant message delivery using Socket.IO with WebSocket protocol
- **Auto-Start Server**: Desktop platforms automatically detect and start the server when app launches
- **Smart Username Validation**: Real-time validation with 800ms debounce, alphanumeric enforcement, and availability checking
- **WhatsApp-Style UI**: Modern chat bubble design with optimal spacing and intuitive layout
- **Avatar System**: Unique colored avatars with user initials for easy identification
- **Typing Indicators**: Animated dots showing when other users are typing
- **Theme Switching**: Seamless light/dark mode toggle available on both login and chat screens
- **Online Users**: Real-time list showing all active users with host indicator
- **Session Management**: Auto-login feature remembers users across app restarts
- **Username Collision Detection**: Automatic logout when username is already in use

### 🛠️ Technical Stack

**Frontend (Flutter)**
- **Flutter** - v3.9.2 - Cross-platform mobile framework
- **Dart** - v3.9.2 - Programming language
- **Socket.IO Client** - v3.0.2 - Real-time bidirectional communication
- **Provider** - v6.1.2 - State management solution
- **SharedPreferences** - v2.3.3 - Local data persistence
- **HTTP** - v1.2.2 - REST API calls for username validation

**Backend (Node.js)**
- **Node.js** - v18+ - Runtime environment
- **Express.js** - v4.21.2 - Web framework for REST API
- **Socket.IO** - v4.8.1 - WebSocket server for real-time events
- **CORS** - v2.8.5 - Cross-origin resource sharing
- **Chart.js** - v4.4.0 - Data visualization for dashboard

### 📱 Platform Support

| Platform | Auto-Start Server | Status |
|----------|------------------|--------|
| Windows | ✅ Yes | Fully Supported |
| macOS | ✅ Yes | Fully Supported |
| Linux | ✅ Yes | Fully Supported |
| Web | ❌ Manual | Fully Supported |
| iOS | ❌ Manual | Requires Remote Server |
| Android | ❌ Manual | Requires Remote Server |

### 🎨 UI/UX Highlights

- **Modern Design**: Clean, Material Design-inspired interface
- **Responsive Layout**: Adapts to all screen sizes
- **WhatsApp-Style Bubbles**: 
  - Time positioned at bottom-right
  - Max width 70% of screen
  - Sharp corner (top-left for received, bottom-right for sent)
  - Compact padding for better space utilization
- **Visual Feedback**: 
  - Real-time server status indicator
  - Username validation with icons (✓ available, ✗ taken)
  - Loading states for all async operations
- **Accessibility**: Support for both light and dark themes

### 📚 Documentation

This release includes comprehensive documentation:

- **[README.md](README.md)** - Complete setup and usage guide
- **[CONTRIBUTING.md](CONTRIBUTING.md)** - Contribution guidelines and code style
- **[CHANGELOG.md](CHANGELOG.md)** - Version history and release notes
- **[SERVER_AUTO_START.md](SERVER_AUTO_START.md)** - Auto-start feature documentation
- **[WEB_PLATFORM.md](WEB_PLATFORM.md)** - Web platform usage guide
- **[server/README.md](server/README.md)** - Complete API documentation
- **[server/SERVER_STARTUP.md](server/SERVER_STARTUP.md)** - Quick start guide

### 🚀 Quick Start

**Desktop (Windows/macOS/Linux):**
```bash
git clone https://github.com/mohammadfirmansyah/websocket_chat_app.git
cd websocket_chat_app
flutter pub get
flutter run -d windows  # or macos / linux
```
Server starts automatically! 🎉

**Web:**
```bash
# Terminal 1 - Start Server
cd websocket_chat_app/server
npm install
npm start

# Terminal 2 - Run App
cd websocket_chat_app
flutter pub get
flutter run -d chrome
```

### 🎯 Use Cases

This project is perfect for:
- **Learning**: Understanding real-time communication with Socket.IO
- **Reference**: Example of Flutter + Node.js integration
- **Starter Template**: Base for building chat applications
- **Portfolio**: Demonstrating full-stack development skills
- **Experimentation**: Testing WebSocket concepts and patterns

### 🔧 Key Technical Implementations

#### 1. Server Auto-Start (Desktop)
- Detects if server is offline
- Automatically launches Node.js process
- Monitors server health
- Platform-specific path resolution

#### 2. Username Validation
- Max length: 20 characters (enforced at TextField level)
- Real-time formatting (lowercase, alphanumeric only)
- Debounced API calls (800ms) for stability
- Prevents concurrent validation requests
- Visual feedback with icons

#### 3. WhatsApp-Style Chat Bubbles
- Stack + Positioned widgets for time placement
- MaxWidth constraint (70% screen)
- BorderRadius with conditional sharp corners
- Compact spacing (12h, 8v padding)
- Small avatars (14px radius)

#### 4. Stable Logout
- Uses `pushAndRemoveUntil` to clear navigation stack
- Socket disconnect before navigation
- Clear SharedPreferences data
- Force logout on username collision

### 📦 What's Included

- ✅ Complete Flutter source code with tutorial-style comments
- ✅ Node.js Socket.IO server with dashboard UI
- ✅ Comprehensive documentation suite (8 files)
- ✅ Platform-specific startup scripts (Windows & Unix)
- ✅ Example configurations and usage patterns
- ✅ Error handling and validation examples

### 🐛 Known Limitations

- **Message Persistence**: Local-only, not synced across devices
- **Authentication**: No user login system (username-based only)
- **Storage**: In-memory (data lost on server restart)
- **Web Platform**: Requires manual server startup
- **Mobile Devices**: Need external server (cannot run locally)

### 🔮 Future Enhancements

Planned features for future releases:
- User authentication and profiles
- Database persistence (MongoDB/PostgreSQL)
- Message encryption
- File and image sharing
- Group chat support
- Push notifications
- Docker containerization

### 📝 Code Quality

- ✅ **Flutter Analyze**: 0 errors, 0 warnings (only 3 super parameter infos)
- ✅ **Comments**: English tutorial-style explanations
- ✅ **Architecture**: Clean code with separation of concerns
- ✅ **Error Handling**: Comprehensive try-catch and validation
- ✅ **Documentation**: README in English, code comments in English

### 🙏 Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **Socket.IO**: For real-time communication library
- **Chart.js**: For beautiful dashboard visualizations
- **Community**: For inspiration and best practices

### 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

### 👨‍💻 Developer

**Mohammad Firman Syah**

- GitHub: [@mohammadfirmansyah](https://github.com/mohammadfirmansyah)
- Project Link: [websocket_chat_app](https://github.com/mohammadfirmansyah/websocket_chat_app)

---

**Built with ❤️ using Flutter & Socket.IO**

*For production use, consider adding authentication, database persistence, and deploying the server to cloud platforms like Heroku, Railway, or Render.*
