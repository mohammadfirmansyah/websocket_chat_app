# Running WebSocket Chat App on Web Platform

## Important Notes for Web Platform

When running this app on **web platform** (Chrome, Edge, Firefox, etc.), the **server auto-start feature is disabled** because web browsers cannot execute system processes like Node.js.

You must **start the server manually** before using the app.

## Quick Start Guide for Web

### Step 1: Start the Server (Required)

Open a terminal and run:

```bash
cd websocket_chat_app/server
npm start
```

**Expected Output:**
```
> websocket-chat-server@1.0.0 start
> node index.js

[SERVER] ✓ Chat Server running on port 3000
[SERVER] Dashboard: http://localhost:3000
[SERVER] Socket.io: ws://localhost:3000
[SERVER] Ready to accept connections
```

✅ Server is now running at `http://localhost:3000`

### Step 2: Run Flutter Web App

Open another terminal and run:

```bash
cd websocket_chat_app
flutter run -d chrome
```

The app will open in Chrome and automatically detect the server status.

### Step 3: Use the App

1. **Check Server Status**: The username screen shows real-time server status
   - 🟢 **Server Online** - Ready to use
   - 🔴 **Server Offline** - Start server manually

2. **Enter Username**: Type your username (2-20 characters, lowercase letters and numbers only)

3. **Start Chatting**: Click "Continue to Chat" and enjoy real-time messaging!

## Server Status Indicators

| Indicator | Status | Action |
|-----------|--------|--------|
| 🟢 Server Online | Server is running and ready | Enter username and continue |
| 🔴 Server Offline | Server is not running | Run `cd server && npm start` in terminal |
| 🟠 Starting Server... | (Desktop only) Server is being launched | Wait a few seconds |
| ⚪ Checking... | Verifying server connection | Please wait |

## Platform Differences

### Web Platform (Chrome, Firefox, Edge)
- ❌ **No auto-start** - Server must be started manually
- ✅ **Real-time status check** - Detects when server comes online
- ✅ **Full chat features** - All functionality works once server is running
- ℹ️ **Manual server message** - Shows "Run: cd server && npm start" when offline

### Desktop Platform (Windows, macOS, Linux)
- ✅ **Auto-start enabled** - Server starts automatically when app launches
- ✅ **Process management** - App manages server lifecycle
- ✅ **Seamless experience** - No manual server startup needed
- ℹ️ **Status message** - Shows "Starting Server..." during launch

## Troubleshooting

### Problem: "Server Offline" Message Won't Go Away

**Solution:**
1. Verify server is running:
   ```bash
   # Check if server process exists
   netstat -ano | findstr :3000  # Windows
   lsof -i :3000                  # macOS/Linux
   ```

2. Test server manually:
   ```bash
   curl http://localhost:3000/api/server/info
   ```

3. Check browser console for errors (F12 → Console tab)

4. Restart server:
   ```bash
   # Stop server: Ctrl+C in terminal
   # Start again: npm start
   ```

### Problem: Server Fails to Start

**Possible Causes:**

1. **Port 3000 already in use**
   ```bash
   # Windows - Kill process on port 3000
   netstat -ano | findstr :3000
   taskkill /PID <PID> /F
   
   # macOS/Linux
   lsof -i :3000
   kill -9 <PID>
   ```

2. **Missing node_modules**
   ```bash
   cd server
   npm install
   npm start
   ```

3. **Node.js not installed**
   - Download from: https://nodejs.org/
   - Verify: `node --version` and `npm --version`

### Problem: Username Validation Not Working

**Solution:**
- Ensure server is running (status shows "Server Online")
- Check that `http://localhost:3000` is accessible
- Wait 800ms after typing for validation to run (debounced)
- Server must be online for real-time username availability check

### Problem: Cannot Connect from Mobile Device

**Solution:**
Web platform runs locally on `localhost` which is not accessible from other devices.

For mobile testing:
1. Use **desktop platforms** (Windows/macOS/Linux) for auto-start
2. Or manually configure server URL to your computer's IP:
   - Edit `lib/utils/server_manager.dart` line 11
   - Edit `lib/screens/username_screen.dart` line 40
   - Edit `lib/screens/chat_screen.dart` line 41
   - Change `localhost` to your IP (e.g., `192.168.1.100`)

## Development Workflow

### Typical Development Session:

1. **Terminal 1** (Server):
   ```bash
   cd websocket_chat_app/server
   npm start
   # Keep this running
   ```

2. **Terminal 2** (Flutter Web):
   ```bash
   cd websocket_chat_app
   flutter run -d chrome
   # Hot reload: press 'r' in terminal
   ```

3. **Browser**: App opens automatically at `http://localhost:PORT`

### Hot Reload Support

- **Flutter Hot Reload**: ✅ Works (press `r` in terminal)
- **Server Hot Reload**: ✅ Works with nodemon (auto-restarts on file changes)
- **Code Changes**: Both frontend and backend support live reloading

## Testing with Multiple Users

### Single Machine Testing:

1. Start server once
2. Open app in multiple browser tabs/windows
3. Use different usernames in each tab
4. Test real-time messaging between tabs

### Multi-Machine Testing:

1. Start server on one computer
2. Note server computer's IP address (e.g., `192.168.1.100`)
3. Update server URL in Flutter code (see "Cannot Connect from Mobile Device" above)
4. Run Flutter app on other machines
5. All devices connect to same server

## Dashboard Access

While server is running, access the dashboard at:

**http://localhost:3000**

Dashboard shows:
- 📊 Active connections chart
- 👥 Online users list
- 💬 Message statistics
- 📝 Server logs
- ⏱️ Uptime counter

## Performance Tips

### For Best Performance:

1. **Use Chrome** - Best DevTools and WebSocket support
2. **Keep server terminal visible** - Monitor real-time logs
3. **Use localhost** - Faster than external IP
4. **Enable hot reload** - Faster development iteration
5. **Check browser console** - Catch client-side errors early

## Security Notes

⚠️ **This is a development setup** - Not suitable for production without:

1. HTTPS/WSS encryption
2. Authentication and authorization
3. Rate limiting and input validation
4. CORS configuration for production domains
5. Environment-specific configuration
6. Database persistence (currently in-memory)

## Next Steps

For production deployment:
- Use desktop platforms (auto-start works)
- Deploy server to cloud (Heroku, AWS, etc.)
- Configure production server URL
- Enable HTTPS and secure WebSocket (WSS)
- Add user authentication
- Implement database persistence

## Summary

| Feature | Web | Desktop |
|---------|-----|---------|
| Server Auto-Start | ❌ No | ✅ Yes |
| Manual Server Required | ✅ Yes | ❌ No |
| Real-time Status | ✅ Yes | ✅ Yes |
| Chat Functionality | ✅ Full | ✅ Full |
| Hot Reload | ✅ Yes | ✅ Yes |
| DevTools | ✅ Yes | ✅ Yes |

**Bottom Line:** Web platform works perfectly, just remember to **start the server manually first**! 🚀
