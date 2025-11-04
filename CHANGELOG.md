# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release of WebSocket Chat App
- Real-time messaging with Socket.IO
- Username validation with availability checking
- Colored avatars with user initials
- Typing indicators with animated dots
- Online users list with host indicator
- Light and dark theme support
- System messages for user events
- Message persistence using SharedPreferences
- Auto-login with session management
- Host management with automatic transfer
- Server auto-start for desktop platforms
- Web platform support with manual server start
- Modern chat bubble design with optimized spacing
- Username collision detection with force logout
- Theme toggle on both login and chat screens
- Real-time server status monitoring
- Comprehensive documentation suite

### Features

#### Frontend (Flutter)
- **Username Screen**
  - Real-time username validation (2-20 characters)
  - Alphanumeric lowercase only with auto-formatting
  - Debounced availability checking (800ms)
  - Server status indicator with visual feedback
  - Theme toggle in AppBar
  - Auto-login with saved session
  - Max length enforcement at TextField level

- **Chat Screen**
  - Modern message bubbles with optimized spacing
  - Time display at bottom-right of bubbles
  - Compact spacing and layout optimization
  - Avatars for received messages (14px radius)
  - Sharp corner positioning (top-left for received, bottom-right for sent)
  - Typing indicators with dot animation
  - Online users bottom sheet
  - Scroll-to-bottom button when scrolled up
  - Message deduplication
  - Host change notifications
  - Stable logout with navigation stack clearing

- **Theme Support**
  - Light and dark mode
  - Orange accent color (#FF9800)
  - Smooth theme transitions
  - Persistent theme preference
  - Toggle available on both screens

#### Backend (Node.js/Socket.IO)
- **Server Features**
  - Socket.IO real-time communication
  - REST API for validation and status
  - In-memory message storage
  - User session management
  - Host tracking and transfer
  - Connection logging
  - CORS enabled for cross-origin requests

- **Dashboard UI**
  - Real-time connection chart (Chart.js)
  - Online users list
  - Message statistics
  - Server logs viewer
  - Uptime counter
  - Visual status indicators

#### Platform Support
- **Desktop (Windows, macOS, Linux)**
  - Automatic server startup
  - Server process management
  - Path detection and resolution
  - Seamless user experience

- **Web (Chrome, Firefox, Edge, Safari)**
  - Manual server start with clear instructions
  - Platform detection
  - Full chat functionality
  - Real-time status monitoring

### Documentation
- `README.md` - Comprehensive project documentation
- `CONTRIBUTING.md` - Contribution guidelines
- `SERVER_AUTO_START.md` - Auto-start feature documentation
- `WEB_PLATFORM.md` - Web platform usage guide
- `server/README.md` - Server API documentation
- `server/SERVER_STARTUP.md` - Quick start guide
- `CHANGELOG.md` - This file

### Technical Stack
- Flutter 3.9.2
- Dart 3.9.2
- Socket.IO Client 3.0.2
- Provider 6.1.2
- SharedPreferences 2.3.3
- HTTP 1.2.2
- Node.js 18+
- Express.js 4.21.2
- Socket.IO Server 4.8.1
- CORS 2.8.5

### Developer Experience
- Hot reload support (Flutter & Node.js)
- Comprehensive logging with debugPrint
- Error handling with user feedback
- Clean architecture with separation of concerns
- Tutorial-style code comments in English
- Multiple platform testing support

## [1.0.0] - 2025-11-04

### Added
- Initial public release
- Complete real-time chat functionality
- Desktop and web platform support
- Comprehensive documentation
- Server auto-start feature
- Modern and intuitive UI design
- Multi-theme support

---

## Version History Notes

### Breaking Changes
None in current version.

### Known Issues
- Server auto-start only works on desktop platforms
- Web platform requires manual server startup
- Message persistence is local-only (not synced across devices)
- No authentication or user profiles
- In-memory storage (data lost on server restart)

### Future Enhancements
Planned features for future releases:
- [ ] User authentication system
- [ ] Message encryption (end-to-end)
- [ ] Database persistence (MongoDB/PostgreSQL)
- [ ] File and image sharing
- [ ] Message reactions and replies
- [ ] User profiles with avatars
- [ ] Group chat support
- [ ] Push notifications
- [ ] Message search functionality
- [ ] Chat history export
- [ ] Voice messages
- [ ] Video call integration
- [ ] Admin panel for server management
- [ ] Rate limiting and spam protection
- [ ] Docker containerization
- [ ] Cloud deployment guides
- [ ] Mobile app optimization
- [ ] Offline mode with sync
- [ ] Message read receipts
- [ ] User blocking/muting

### Migration Guide
No migration needed for first release.

---

## How to Update

### Updating Flutter Dependencies
```bash
flutter pub upgrade
flutter pub get
```

### Updating Server Dependencies
```bash
cd server
npm update
npm install
```

### Version Checking
```bash
# Flutter version
flutter --version

# Node.js version
node --version
npm --version

# Server version
cd server
npm list socket.io express
```

---

## Support

For questions or issues, please:
- Check documentation files
- Search existing GitHub issues
- Create a new issue if needed
- Contact maintainer: Mohammad Firman Syah

---

**Note**: This is a development/learning project. For production use, additional security and scalability features are recommended.
