# Server Startup Guide

## Quick Start

### 1. Install Dependencies (First Time Only)

```bash
cd server
npm install
```

### 2. Start Server

#### Option A: Production Mode
```bash
cd server
npm start
```

#### Option B: Development Mode (Auto-reload)
```bash
cd server
npm run dev
```

#### Option C: PowerShell (Windows)
```powershell
Set-Location "C:\Users\moham\AndroidStudioProjects\websocket_chat_app\server"
node index.js
```

### 3. Access Dashboard

Open browser:
```
http://localhost:3000
```

### 4. Connect Flutter App

Update Flutter app to use:
```dart
static const String serverUrl = 'http://localhost:3000';
```

For physical device, use computer IP:
```dart
static const String serverUrl = 'http://192.168.1.100:3000';
```

## Server Features

- ✅ Real-time messaging with Socket.IO
- ✅ User management and tracking
- ✅ Automatic host assignment
- ✅ Message history (last 100 messages)
- ✅ Typing indicators
- ✅ Username validation API
- ✅ Beautiful web dashboard with charts
- ✅ Real-time server logs
- ✅ RESTful API endpoints

## Dashboard URL

```
http://localhost:3000
```

The dashboard shows:
- Connected users count
- Total messages
- Current host
- Activity charts
- User list with status
- Server logs (real-time)
- API endpoints documentation

## Troubleshooting

### Port Already in Use

If port 3000 is busy, server auto-retries on next port (3001, 3002, etc.)

Or manually specify:
```bash
PORT=3001 npm start
```

### Cannot Connect from Flutter

1. Check server is running: `http://localhost:3000`
2. For physical device, use computer IP address
3. Check firewall allows connections on port 3000

### Find Computer IP Address

```bash
# Windows
ipconfig

# macOS/Linux
ifconfig
```

Look for IPv4 Address (e.g., 192.168.1.100)

## Server API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/status` | Server status |
| GET | `/api/users` | Connected users |
| GET | `/api/messages` | Chat history |
| GET | `/api/server/info` | Server info |
| GET | `/api/logs` | Server logs |
| GET | `/api/usage` | Usage metrics |
| GET | `/api/charts/history` | Chart data |
| GET | `/api/charts/hosts` | Host history |
| POST | `/api/validate-username` | Username validation |

## Stop Server

Press `Ctrl+C` in terminal where server is running.

## Built With

- Node.js v18+
- Express.js v4.21.2
- Socket.IO v4.8.1
- Chart.js v4.4.0 (CDN)
