# Server Auto-Start Feature

## Overview
The websocket_chat_app now includes automatic server startup functionality. When you open the application, it will automatically detect if the server is offline and attempt to start it.

## How It Works

### 1. Server Status Detection
- When the app launches, it checks if the server is running at `http://localhost:3000`
- The status is displayed on the username screen with a visual indicator

### 2. Automatic Server Launch
If the server is offline, the app will:
1. Locate the `server` directory in the project root
2. Verify `node_modules` exists (npm dependencies installed)
3. Execute `npm start` in the server directory
4. Wait for the server to become responsive
5. Update the UI to reflect the server status

### 3. Status Indicators

The username screen shows real-time server status:

- 🟢 **Server Online** - Server is running and ready
  - Shows active user count
  
- 🟠 **Starting Server...** - Server is being launched
  - Displays loading spinner
  - Shows "Please wait" message
  
- 🔴 **Server Offline** - Server failed to start or is unavailable
  - Shows "Cannot connect to server" message

### 4. Continuous Monitoring
- The app checks server status every 3 seconds
- Automatically updates the UI when server status changes
- Displays current number of active users when online

## Technical Implementation

### Files Modified

1. **lib/utils/server_manager.dart** (NEW)
   - `ServerManager` class for server lifecycle management
   - `isServerOnline()` - Check if server is responsive
   - `startServer()` - Launch server process
   - `initialize()` - Auto-detect and start if needed
   - Platform-specific command handling (Windows/Unix)

2. **lib/screens/username_screen.dart** (MODIFIED)
   - Added `_initializeServer()` method called in `initState()`
   - Enhanced `_buildServerStatus()` widget with 4 states
   - Added `_connectionStatus` values: `'checking'`, `'starting'`, `'connected'`, `'disconnected'`

3. **lib/screens/chat_screen.dart** (NO CHANGES)
   - Existing Socket.IO connection logic remains unchanged

### Server Process Management

The `ServerManager` uses Flutter's `Process` API to:
- Start `npm start` in detached mode
- Run in shell context for proper npm execution
- Work across platforms (Windows, macOS, Linux)

**Windows:**
```dart
Process.start('npm', ['start'], 
  workingDirectory: serverPath,
  mode: ProcessStartMode.detached,
  runInShell: true);
```

**Unix/Linux/macOS:**
```dart
Process.start('npm', ['start'], 
  workingDirectory: serverPath,
  mode: ProcessStartMode.detached,
  runInShell: true);
```

## Prerequisites

### For Auto-Start to Work:
1. ✅ Node.js installed and in PATH
2. ✅ Server dependencies installed (`npm install` in `server/` directory)
3. ✅ Server directory exists at project root
4. ✅ `package.json` with valid start script

### Verification Steps:

```bash
# 1. Check Node.js is installed
node --version
npm --version

# 2. Install server dependencies
cd server
npm install

# 3. Test manual start (optional)
npm start
```

## User Experience Flow

### First Launch (Server Offline)
1. User opens app
2. Username screen appears with "Starting Server..." indicator
3. App launches server process in background (3-5 seconds)
4. Status changes to "Server Online" with user count
5. User can enter username and continue to chat

### Subsequent Launches (Server Already Running)
1. User opens app
2. App detects server is already online
3. Shows "Server Online" immediately
4. User can proceed without delay

### Server Startup Failure
1. If server fails to start (missing dependencies, port in use, etc.)
2. Status shows "Server Offline"
3. User sees error state with red indicator
4. Manual intervention required (check logs, restart manually)

## Error Handling

### Common Issues:

**1. Port Already in Use:**
- Error: `EADDRINUSE: address already in use :::3000`
- Solution: Kill existing process or change port in server config

**2. Missing node_modules:**
- Error: Cannot find module 'express'
- Solution: Run `npm install` in `server/` directory

**3. Node.js Not in PATH:**
- Error: 'npm' is not recognized as an internal or external command
- Solution: Install Node.js or add to system PATH

**4. Permission Issues (Linux/macOS):**
- Error: Permission denied
- Solution: Check file permissions for server directory

## Debugging

### Enable Debug Logs:

The app prints detailed logs to console:

```dart
debugPrint('[ServerManager] Checking server status...');
debugPrint('[ServerManager] Server is offline, attempting to start...');
debugPrint('[ServerManager] ✅ Server started successfully');
debugPrint('[ServerManager] ❌ Server failed to start');
```

### Check Server Logs:

If auto-start fails, manually run server to see error messages:

```bash
cd server
npm start
```

### Verify Server Process:

**Windows:**
```powershell
# Check if Node.js is running on port 3000
netstat -ano | findstr :3000

# Kill process by PID if needed
taskkill /PID <PID> /F
```

**Unix/Linux/macOS:**
```bash
# Check if Node.js is running on port 3000
lsof -i :3000

# Kill process by PID if needed
kill -9 <PID>
```

## Manual Server Control

### If you prefer manual server control:

1. **Disable Auto-Start:**
   - Comment out `_initializeServer()` call in `username_screen.dart`'s `initState()`

2. **Start Server Manually:**
   ```bash
   # Windows
   server\start_server.bat
   
   # Unix/Linux/macOS
   bash server/start_server.sh
   ```

3. **Stop Server:**
   - Press `Ctrl+C` in terminal where server is running
   - Or kill the Node.js process

## Performance Considerations

- **Startup Time:** Server launch adds 3-5 seconds to first app launch
- **Resource Usage:** Node.js server runs in background (~50-100MB RAM)
- **Battery Impact:** Minimal - server only active when app is in use
- **Network:** Server runs locally (localhost), no external network needed

## Future Enhancements

Potential improvements for production:
- [ ] Server health monitoring with automatic restart
- [ ] Configurable server port in app settings
- [ ] Better error messages with actionable solutions
- [ ] Server log viewer in app UI
- [ ] Option to use remote server instead of local
- [ ] Server version compatibility check

## Testing

### Test Auto-Start Feature:

1. **Test Case 1: Server Offline**
   ```bash
   # 1. Ensure server is not running
   # 2. Launch Flutter app
   # 3. Observe "Starting Server..." status
   # 4. Wait 3-5 seconds
   # 5. Verify status changes to "Server Online"
   ```

2. **Test Case 2: Server Already Running**
   ```bash
   # 1. Start server manually: cd server && npm start
   # 2. Launch Flutter app
   # 3. Verify "Server Online" appears immediately
   # 4. No duplicate server processes created
   ```

3. **Test Case 3: Server Startup Failure**
   ```bash
   # 1. Remove node_modules: rm -rf server/node_modules
   # 2. Launch Flutter app
   # 3. Observe "Starting Server..." then "Server Offline"
   # 4. Restore node_modules: cd server && npm install
   ```

## Platform Support

| Platform | Auto-Start Support | Notes |
|----------|-------------------|-------|
| Windows | ✅ Yes | Uses `npm` command with runInShell |
| macOS | ✅ Yes | Requires Node.js in PATH |
| Linux | ✅ Yes | Requires Node.js in PATH |
| iOS | ❌ No | Cannot run Node.js server on iOS device |
| Android | ❌ No | Cannot run Node.js server on Android device |
| Web | ⚠️ Partial | Requires external server (cannot auto-start) |

**Note:** For mobile platforms (iOS/Android), you must run the server separately on a computer and connect to its IP address instead of `localhost`.

## Configuration

### Change Server URL:

If running server on different machine or port:

1. Edit `lib/utils/server_manager.dart`:
   ```dart
   static const String serverUrl = 'http://192.168.1.100:3000';
   ```

2. Edit `lib/screens/username_screen.dart`:
   ```dart
   static const String serverUrl = 'http://192.168.1.100:3000';
   ```

3. Edit `lib/screens/chat_screen.dart`:
   ```dart
   static const String serverUrl = 'http://192.168.1.100:3000';
   ```

### Disable Auto-Start:

To disable automatic server startup:

```dart
// In username_screen.dart initState()
@override
void initState() {
  super.initState();
  // _initializeServer(); // Comment this line
  _checkExistingSession();
  _checkServerStatus();
  _startServerStatusTimer();
  _usernameController.addListener(_onUsernameChanged);
}
```

## Conclusion

The auto-start feature provides a seamless user experience by automatically managing the server lifecycle. Users can open the app and start chatting without manually starting the server first.

For development and testing, the server can still be controlled manually if needed. The app gracefully handles all scenarios: server already running, server needs to start, or server startup failure.
