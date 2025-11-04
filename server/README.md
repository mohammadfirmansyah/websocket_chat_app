# 🚀 ChatHub Server

Socket.IO backend server for Flutter ChatHub application with real-time messaging, typing indicators, and comprehensive dashboard monitoring.

## ✨ Features

- **Real-time Messaging**: Instant message delivery using Socket.IO
- **User Management**: Track online users and session history
- **Host System**: Automatic host assignment (first user becomes host)
- **Typing Indicators**: See when users are typing
- **Message History**: Persist last 100 messages
- **Username Validation**: Real-time availability checking
- **Dashboard UI**: Beautiful web dashboard with live statistics
- **Activity Charts**: Visualize user connections and message flow
- **Server Logs**: Real-time log streaming to dashboard

## 🛠️ Technologies Used

- **Node.js** - Runtime environment
- **Express.js** - v4.21.2 - Web framework
- **Socket.IO** - v4.8.1 - Real-time bidirectional communication
- **CORS** - v2.8.5 - Cross-origin resource sharing
- **Chart.js** - v4.4.0 - Data visualization (CDN)

## 📂 Project Structure

```
server/
├── index.js           # Main server file with Socket.IO and Express
├── package.json       # Dependencies and scripts
└── README.md          # Server documentation
```

## 🚀 Setup & Installation

### Prerequisites

- **Node.js** >= 18.0
- **npm** or **yarn**

### Installation Steps

1. **Navigate to server directory:**
   ```bash
   cd server
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

## 💻 Usage / How to Run

### Start Server (Production)

```bash
npm start
```

Server will start on port **3000** (or next available port if 3000 is busy).

### Start Server (Development with Auto-Reload)

```bash
npm run dev
```

Uses `nodemon` for automatic restart on file changes.

### Access Dashboard

Open your browser and navigate to:

```
http://localhost:3000
```

You'll see a beautiful dashboard with:
- Real-time statistics (connected users, messages, host)
- Live activity charts
- Connected users list
- Host history timeline
- Available API endpoints
- Real-time server logs

## 📡 API Endpoints

### GET `/api/status`
Returns server status and timestamp.

**Response:**
```json
{
  "status": "Server is running",
  "timestamp": "2025-11-04T10:00:00.000Z",
  "port": 3000
}
```

### GET `/api/users`
Returns list of all connected users.

**Response:**
```json
{
  "totalUsers": 3,
  "currentHost": "socket-id-123",
  "users": [
    {
      "socketId": "socket-id-123",
      "username": "alice",
      "joinedAt": "2025-11-04T10:00:00.000Z",
      "isHost": true
    }
  ]
}
```

### GET `/api/messages`
Returns chat message history (last 100 messages).

**Response:**
```json
{
  "totalMessages": 15,
  "messages": [
    {
      "id": "msg-1730700000000-0001",
      "text": "Hello World",
      "sender": "alice",
      "timestamp": "2025-11-04T10:00:00.000Z",
      "time": "10:00"
    }
  ]
}
```

### GET `/api/server/info`
Returns comprehensive server information.

**Response:**
```json
{
  "serverStatus": "active",
  "timestamp": "2025-11-04T10:00:00.000Z",
  "totalConnections": 3,
  "onlineUsers": ["alice", "bob", "charlie"],
  "currentHost": "alice",
  "totalMessages": 15,
  "features": [
    "Real-time messaging",
    "Typing indicators",
    "User join/leave notifications"
  ]
}
```

### GET `/api/logs`
Returns server logs (last 500 entries).

**Response:**
```json
{
  "totalLogs": 25,
  "logs": [
    {
      "timestamp": "2025-11-04T10:00:00.000Z",
      "message": "[USER JOINED] alice (socket-id-123)"
    }
  ]
}
```

### GET `/api/usage`
Returns user activity metrics (logins and messages per minute).

**Response:**
```json
{
  "activityHistory": [
    {
      "timestamp": "2025-11-04T10:00:00.000Z",
      "minute": 29011666,
      "userLogins": 2,
      "messagesCount": 10,
      "totalUsers": 3
    }
  ],
  "currentMinute": {
    "logins": 1,
    "messages": 5,
    "totalUsers": 3
  }
}
```

### GET `/api/charts/history`
Returns historical data for charts.

**Response:**
```json
{
  "userCountHistory": [
    {
      "timestamp": "2025-11-04T10:00:00.000Z",
      "count": 3
    }
  ],
  "messageCountHistory": [
    {
      "timestamp": "2025-11-04T10:00:00.000Z",
      "count": 15
    }
  ],
  "serverStartTime": 1730700000000
}
```

### GET `/api/charts/hosts`
Returns host change history.

**Response:**
```json
{
  "hostHistory": [
    {
      "host": "alice",
      "action": "start",
      "timestamp": "2025-11-04T10:00:00.000Z"
    }
  ]
}
```

### POST `/api/validate-username`
Validates username availability.

**Request Body:**
```json
{
  "username": "alice"
}
```

**Response (Available):**
```json
{
  "available": true
}
```

**Response (Taken):**
```json
{
  "available": false,
  "reason": "Username is already in use"
}
```

## 🔌 Socket.IO Events

### Client → Server Events

| Event | Data | Description |
|-------|------|-------------|
| `userJoined` | `{ username: string }` | User joins the chat |
| `chatMessage` | `{ text: string, sender: string, timestamp: string, time: string }` | Send a message |
| `userTyping` | `{ username: string, isTyping: boolean }` | Typing indicator |
| `userLeft` | `{ username: string }` | User leaves the chat |

### Server → Client Events

| Event | Data | Description |
|-------|------|-------------|
| `chatHistory` | `{ messages: array, host: string, timestamp: string }` | Full chat history (sent to new users) |
| `chatMessage` | `{ id: string, text: string, sender: string, timestamp: string, time: string }` | New message broadcast |
| `userJoined` | `{ username: string, timestamp: string }` | User joined notification |
| `userLeft` | `{ username: string }` | User left notification |
| `userTyping` | `{ username: string, isTyping: boolean }` | Typing indicator |
| `onlineUsers` | `array of usernames` | Updated list of online users |
| `hostChanged` | `{ host: string, timestamp: string }` | New host assigned |
| `noHost` | - | No users remaining, clear chat |
| `usernameTaken` | - | Username already in use (followed by disconnect) |
| `serverLog` | `{ timestamp: string, message: string }` | Real-time server log |
| `dashboardUpdate` | `{ totalUsers: number, totalMessages: number, currentHost: string }` | Dashboard statistics |
| `userChartUpdate` | `{ userCountHistory: array }` | User count chart update |
| `messageChartUpdate` | `{ messageCountHistory: array }` | Message count chart update |

## 🔧 Configuration

### Port Configuration

By default, server runs on port **3000**. You can change this via environment variable:

```bash
PORT=5000 npm start
```

If port is already in use, server will automatically try the next available port.

### Message History Limit

Server stores last **100 messages** in memory. Adjust in `index.js`:

```javascript
if (chatMessages.length > 100) {
  chatMessages.shift();
}
```

### Log Retention

Server keeps last **500 log entries**. Adjust in `index.js`:

```javascript
const MAX_LOGS = 500;
```

## 🐛 Troubleshooting

### Port Already in Use

**Problem**: "Error: listen EADDRINUSE: address already in use :::3000"

**Solution**: Server automatically tries next port. Or manually specify:
```bash
PORT=3001 npm start
```

### CORS Issues

**Problem**: Frontend cannot connect to server

**Solution**: Server allows all origins by default (`origin: '*'`). For production, update CORS settings in `index.js`:
```javascript
app.use(cors({
  origin: 'https://your-flutter-app.com',
  methods: ['GET', 'POST'],
  credentials: true
}));
```

### Socket Connection Timeout

**Problem**: Flutter app cannot connect to Socket.IO

**Solution**: Ensure server is running and Flutter app uses correct URL:
- Development: `http://localhost:3000`
- Physical device: Use computer's IP address (e.g., `http://192.168.1.100:3000`)

## 📊 Dashboard Features

The web dashboard (`http://localhost:3000`) provides:

1. **Real-time Statistics**
   - Connected users count
   - Total messages count
   - Current host username

2. **Connected Users List**
   - Username with avatar
   - Connection time
   - Host indicator
   - Online status

3. **Activity Charts**
   - Connected Users Over Time (line chart)
   - Total Messages Over Time (line chart)
   - Interactive hover tooltips
   - Auto-refresh every 2 seconds

4. **Host History**
   - Timeline of host changes
   - Host start/stop events
   - Timestamps for each change

5. **Server Status**
   - Server start time
   - Current uptime
   - Last update timestamp

6. **API Endpoints List**
   - All available REST endpoints
   - HTTP methods (GET/POST)
   - Endpoint paths

7. **Real-time Server Logs**
   - Live log streaming via Socket.IO
   - Color-coded messages
   - Auto-scroll to latest
   - Last 500 entries displayed

## 🤝 Contributing

We welcome contributions! To contribute:

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License. See the **[LICENSE](../LICENSE)** file for details.

## 👨‍💻 Developer

- **Mohammad Firman Syah**
- **Project Link:** [https://github.com/mohammadfirmansyah/websocket_chat_app](https://github.com/mohammadfirmansyah/websocket_chat_app)

---

**Built with ❤️ using Node.js & Socket.IO**
