const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const os = require('os');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// CORS middleware - Allow requests from any origin (needed for web client at localhost:8081)
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  credentials: false,
  optionsSuccessStatus: 200
}));

// Middleware untuk parse JSON
app.use(express.json());
app.use(express.static('public')); // Serve static files

// Track connected users - Map of socketId -> { username, joinedAt }
const connectedUsers = new Map();
// Track chat messages for history
const chatMessages = [];
// Track host (first user becomes host, when host leaves
let currentHost = null;
let currentHostUsername = null;
// Track server logs for realtime display
const serverLogs = [];
const MAX_LOGS = 500;

// Track user activity metrics for graphing (logins and messages per minute)
const activityHistory = []; // Array of { timestamp, minute, userLogins, messagesCount, totalUsers }
const MAX_ACTIVITY_HISTORY = 120; // Keep last 120 minutes of data
let currentMinuteLogins = 0;
let currentMinuteMessages = 0;
let lastMinuteMarked = null;
const serverStartTime = Date.now();

// Track history data for charts
const userCountHistory = []; // Array of { timestamp, count }
const messageCountHistory = []; // Array of { timestamp, count }
const hostHistory = []; // Array of { host, action: 'start'|'stop', timestamp }
const MAX_HISTORY_POINTS = 100; // Keep last 100 data points for charts

// Generate unique message ID dengan counter untuk prevent duplicate
let messageIdCounter = 0;
const generateUniqueMessageId = () => {
  const timestamp = Date.now();
  const counter = (++messageIdCounter % 10000).toString().padStart(4, '0');
  return `msg-${timestamp}-${counter}`;
};

// Helper function to add log
function addLog(message) {
  const timestamp = new Date().toISOString();
  const logEntry = { timestamp, message };
  serverLogs.push(logEntry);
  if (serverLogs.length > MAX_LOGS) {
    serverLogs.shift();
  }
  console.log(message);
  // Broadcast log to all connected clients via socket
  io.emit('serverLog', logEntry);
}

// Function to track user activity metrics (logins and messages per minute)
function trackActivityMetrics() {
  try {
    const now = new Date();
    const currentMinute = Math.floor(now.getTime() / 60000); // Minute since epoch

    // If we've moved to a new minute, record the previous minute's data
    if (lastMinuteMarked !== null && lastMinuteMarked !== currentMinute) {
      const activityRecord = {
        timestamp: new Date(lastMinuteMarked * 60000).toISOString(),
        minute: lastMinuteMarked,
        userLogins: currentMinuteLogins,
        messagesCount: currentMinuteMessages,
        totalUsers: connectedUsers.size,
        totalMessagesAll: chatMessages.length
      };

      activityHistory.push(activityRecord);
      if (activityHistory.length > MAX_ACTIVITY_HISTORY) {
        activityHistory.shift();
      }

      // Reset counters for new minute
      currentMinuteLogins = 0;
      currentMinuteMessages = 0;
    }

    lastMinuteMarked = currentMinute;
    return true;
  } catch (err) {
    console.error('Error tracking activity:', err.message);
    return false;
  }
}

// Function to record user count history for charts and emit updates
function recordUserCount() {
  const timestamp = new Date().toISOString();
  userCountHistory.push({ timestamp, count: connectedUsers.size });
  if (userCountHistory.length > MAX_HISTORY_POINTS) {
    userCountHistory.shift();
  }
  io.emit('userChartUpdate', { userCountHistory });
}

// Function to record message count history for charts and emit updates
function recordMessageCount() {
  const timestamp = new Date().toISOString();
  messageCountHistory.push({ timestamp, count: chatMessages.length });
  if (messageCountHistory.length > MAX_HISTORY_POINTS) {
    messageCountHistory.shift();
  }
  io.emit('messageChartUpdate', { messageCountHistory });
}

// Function to record host change
function recordHostChange(host, action) {
  const timestamp = new Date().toISOString();
  hostHistory.push({ host, action, timestamp });
  if (hostHistory.length > 100) {
    hostHistory.shift(); // Keep last 100 host changes
  }
}

// Start tracking activity every 10 seconds (will record per minute)
setInterval(trackActivityMetrics, 10000);

// Initialize activity tracking
trackActivityMetrics();
recordUserCount();
recordMessageCount();

// REST API Endpoints
app.get('/api/status', (req, res) => {
  res.json({
    status: 'Server is running',
    timestamp: new Date().toISOString(),
    port: 3000
  });
});

// Get all connected users
app.get('/api/users', (req, res) => {
  const users = Array.from(connectedUsers.entries()).map(([socketId, data]) => ({
    socketId,
    username: data.username,
    joinedAt: data.joinedAt,
    isHost: currentHost === socketId
  }));

  res.json({
    totalUsers: users.length,
    currentHost,
    users
  });
});

// Get chat messages history
app.get('/api/messages', (req, res) => {
  res.json({
    totalMessages: chatMessages.length,
    messages: chatMessages
  });
});

// Get server info including host
app.get('/api/server/info', (req, res) => {
  const onlineUsers = Array.from(connectedUsers.values()).map(u => u.username);

  res.json({
    serverStatus: 'active',
    timestamp: new Date().toISOString(),
    totalConnections: connectedUsers.size,
    onlineUsers,
    currentHost: currentHostUsername || null,
    totalMessages: chatMessages.length,
    features: [
      'Real-time messaging',
      'Typing indicators',
      'User join/leave notifications',
      'Peer-to-peer host management',
      'Message history',
      'Username validation',
      'Realtime log viewer'
    ]
  });
});

// Get server logs
app.get('/api/logs', (req, res) => {
  res.json({
    totalLogs: serverLogs.length,
    logs: serverLogs
  });
});

// Get user activity metrics history for graphing (logins and messages per minute)
app.get('/api/usage', (req, res) => {
  res.json({
    activityHistory: activityHistory,
    latest: activityHistory.length > 0 ? activityHistory[activityHistory.length - 1] : null,
    currentMinute: {
      logins: currentMinuteLogins,
      messages: currentMinuteMessages,
      totalUsers: connectedUsers.size
    }
  });
});

// Get chart history data
app.get('/api/charts/history', (req, res) => {
  res.json({
    userCountHistory: userCountHistory,
    messageCountHistory: messageCountHistory,
    serverStartTime: serverStartTime
  });
});

// Get host history
app.get('/api/charts/hosts', (req, res) => {
  res.json({
    hostHistory: hostHistory
  });
});

// Validate username availability
app.post('/api/validate-username', (req, res) => {
  const { username } = req.body;

  if (!username || typeof username !== 'string') {
    return res.status(400).json({ available: false, reason: 'Username is required' });
  }

  // Enforce lowercase and trim
  const trimmed = username.toLowerCase().trim();

  if (trimmed.length < 2) {
    return res.status(400).json({ available: false, reason: 'Username must be at least 2 characters' });
  }

  if (trimmed.length > 20) {
    return res.status(400).json({ available: false, reason: 'Username must be at most 20 characters' });
  }

  // Enforce lowercase letters and numbers only
  const validPattern = /^[a-z0-9]+$/;
  if (!validPattern.test(trimmed)) {
    return res.status(400).json({ available: false, reason: 'Username can only contain lowercase letters and numbers' });
  }

  // Check if username is already in use
  const isInUse = Array.from(connectedUsers.values()).some(
    user => user.username === trimmed // Direct comparison since it's already lowercase
  );

  if (isInUse) {
    return res.status(200).json({ available: false, reason: 'Username is already in use' });
  }

  res.json({ available: true });
});

// Root endpoint - show HTML dashboard with all info on single page
app.get('/', (req, res) => {
  res.send(`
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Socket Chat Server - Dashboard</title>
      <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
          background: linear-gradient(135deg, #FF8C42 0%, #FF6B35 100%);
          color: #1F2937;
          min-height: 100vh;
          padding: 30px 20px;
        }
        .container { max-width: 1400px; margin: 0 auto; }
        .header {
          background: white;
          padding: 30px;
          border-radius: 16px;
          margin-bottom: 24px;
          box-shadow: 0 8px 16px rgba(0,0,0,0.12);
        }
        .header h1 { color: #FF8C42; margin-bottom: 8px; font-size: 32px; }
        .header p { color: #6B7280; font-size: 14px; margin-bottom: 12px; }
        .status-badge {
          display: inline-flex;
          align-items: center;
          gap: 8px;
          padding: 8px 16px;
          background: linear-gradient(135deg, #10B981 0%, #059669 100%);
          color: white;
          border-radius: 8px;
          font-size: 13px;
          font-weight: 600;
        }
        .status-dot {
          width: 8px;
          height: 8px;
          border-radius: 50%;
          background: #FFFFFF;
          animation: pulse 2s infinite;
        }
        @keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.5; } }

        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 24px; margin-bottom: 24px; }
        .stat-card {
          background: white;
          padding: 24px;
          border-radius: 16px;
          box-shadow: 0 4px 12px rgba(0,0,0,0.08);
          border: 1px solid #E5E7EB;
          display: flex;
          flex-direction: column;
        }
        .stat-card h3 { font-size: 12px; color: #6B7280; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 12px; font-weight: 600; }
        .stat-content {
          flex-grow: 1;
          display: flex;
          flex-direction: column;
          justify-content: center;
        }
        .stat-number { font-size: 36px; font-weight: 800; color: #FF8C42; margin-bottom: 8px; line-height: 1; }
        .stat-label { font-size: 14px; color: #9CA3AF; }

        .section { background: white; padding: 24px; border-radius: 16px; margin-bottom: 24px; box-shadow: 0 4px 12px rgba(0,0,0,0.08); }
        .section h2 { color: #FF8C42; margin-bottom: 18px; font-size: 18px; display: flex; align-items: center; gap: 10px; }

        .users-list { display: grid; gap: 10px; }
        .user-item {
          padding: 12px 16px;
          background: #F9FAFB;
          border-radius: 8px;
          border-left: 4px solid #FF8C42;
          display: flex;
          justify-content: space-between;
          align-items: center;
          font-size: 14px;
        }
        .user-name { font-weight: 600; color: #1F2937; }
        .user-info { display: flex; gap: 10px; align-items: center; }
        .user-time { color: #9CA3AF; font-size: 12px; }
        .user-status-container {
          display: flex;
          align-items: center;
          gap: 8px;
        }
        .user-status {
          display: inline-flex;
          align-items: center;
          gap: 6px;
          padding: 4px 10px;
          background: #D1FAE5;
          color: #059669;
          border-radius: 9999px;
          font-size: 11px;
          font-weight: 600;
          line-height: 1;
        }
        .user-host {
          display: inline-flex;
          align-items: center;
          gap: 4px;
          padding: 4px 10px;
          background: #FEE2E2;
          color: #DC2626;
          border-radius: 9999px;
          font-size: 11px;
          font-weight: 600;
          line-height: 1;
        }
        .empty-state { text-align: center; padding: 32px 20px; color: #9CA3AF; }

        .charts-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; margin-bottom: 24px; }
        .chart-card {
          background: white;
          padding: 20px;
          border-radius: 16px;
          box-shadow: 0 4px 12px rgba(0,0,0,0.08);
          border: 1px solid #E5E7EB;
        }
        .chart-card h3 { color: #1F2937; font-size: 14px; margin-bottom: 12px; font-weight: 600; }
        .chart-container {
          position: relative;
          height: 200px;
          width: 100%;
        }
        .chart-canvas {
          border-radius: 8px;
          background: #F9FAFB;
        }
        .usage-bar {
          display: flex;
          align-items: center;
          margin: 12px 0;
          gap: 10px;
        }
        .usage-label { font-size: 12px; color: #6B7280; min-width: 80px; font-weight: 600; }
        .usage-bar-container {
          flex: 1;
          height: 8px;
          background: #E5E7EB;
          border-radius: 4px;
          overflow: hidden;
        }
        .usage-bar-fill { height: 100%; background: linear-gradient(90deg, #FF8C42 0%, #FF6B35 100%); transition: width 0.3s ease; }
        .usage-value { font-size: 12px; color: #1F2937; font-weight: 600; min-width: 40px; text-align: right; }

        .logs-container {
          background: #1F2937;
          color: #10B981;
          padding: 16px;
          border-radius: 8px;
          font-family: 'Monaco', 'Courier New', monospace;
          font-size: 12px;
          line-height: 1.6;
          max-height: 400px;
          overflow-y: scroll;
          border: 1px solid #374151;
          scrollbar-width: thin;
          scrollbar-color: #FF8C42 #374151;
        }
        .logs-container::-webkit-scrollbar {
          width: 12px;
        }
        .logs-container::-webkit-scrollbar-track {
          background: #374151;
          border-radius: 10px;
        }
        .logs-container::-webkit-scrollbar-thumb {
          background: #FF8C42;
          border-radius: 10px;
          border: 3px solid #374151;
        }
        .logs-container::-webkit-scrollbar-thumb:hover {
          background: #FF6B35;
        }
        .log-entry { margin: 4px 0; white-space: pre-wrap; word-break: break-all; }
        .log-time { color: #6B7280; font-weight: 600; }
        .log-message { color: #10B981; }

        .api-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
          gap: 24px;
        }
        .api-item {
          display: flex;
          align-items: center;
          font-family: 'Monaco', 'Courier New', monospace;
          font-size: 14px;
        }
        .api-brace {
          font-size: 48px;
          color: #FF8C42;
          margin-right: 16px;
          font-weight: 100;
        }
        .api-method {
          font-weight: 600;
          margin-right: 12px;
        }
        .api-method-get {
          color: #F59E0B;
        }
        .api-method-post {
          color: #FF6B35;
        }
        .api-path {
          color: #374151;
        }

        .host-history-container {
          background: #F9FAFB;
          padding: 16px;
          border-radius: 8px;
          font-size: 13px;
          color: #4B5563;
          line-height: 1.8;
          max-height: 300px;
          overflow-y: auto;
        }

        .host-history-item {
          display: flex;
          align-items: center;
          gap: 10px;
          padding: 4px 0;
          border-bottom: 1px solid #F3F4F6;
        }
        .host-history-item:last-child {
          border-bottom: none;
        }

        @media (max-width: 768px) {
          .grid { grid-template-columns: 1fr; }
          .api-grid { grid-template-columns: 1fr; }
          .stat-number { font-size: 28px; }
        }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>🚀 Socket Chat Server Dashboard</h1>
          <p>Real-time monitoring and control center</p>
          <div class="status-badge">
            <span class="status-dot"></span>
            Server Active
          </div>
        </div>

        <!-- Statistics Summary - Simplified -->
        <div class="grid" id="statsGrid">
          <div class="stat-card">
            <h3>👥 Connected Users</h3>
            <div class="stat-content">
              <div class="stat-number" id="totalUsers">0</div>
              <div class="stat-label">currently online</div>
            </div>
          </div>
          <div class="stat-card">
            <h3>💬 Total Messages</h3>
            <div class="stat-content">
              <div class="stat-number" id="totalMessages">0</div>
              <div class="stat-label">all chat messages</div>
            </div>
          </div>
          <div class="stat-card">
            <h3>👑 Current Host</h3>
            <div class="stat-content">
              <div class="stat-number" id="currentHost">None</div>
              <div class="stat-label">session host</div>
            </div>
          </div>
        </div>

        <!-- Connected Users Section -->
        <div class="section">
          <h2>👥 Connected Users</h2>
          <div id="usersList" class="users-list">
            <div class="empty-state">⏳ Loading users...</div>
          </div>
        </div>

        <!-- Activity Charts Section -->
        <div class="section">
          <h2>📈 Activity Charts</h2>
          <div class="charts-grid">
            <div class="chart-card">
              <h3>👥 Connected Users Over Time</h3>
              <div class="chart-container">
                <canvas id="usersChart" class="chart-canvas"></canvas>
              </div>
              <div id="usersChart-timestamp" class="chart-timestamp" style="text-align: center; font-size: 12px; color: #9CA3AF; margin-top: 8px;"></div>
            </div>
            <div class="chart-card">
              <h3>💬 Total Messages Over Time</h3>
              <div class="chart-container">
                <canvas id="messagesChart" class="chart-canvas"></canvas>
              </div>
              <div id="messagesChart-timestamp" class="chart-timestamp" style="text-align: center; font-size: 12px; color: #9CA3AF; margin-top: 8px;"></div>
            </div>
          </div>
        </div>

        <!-- Host History Section -->
        <div class="section">
          <h2>👑 Host History</h2>
          <div id="hostHistory" class="host-history-container">
            Loading host history...
          </div>
        </div>

        <!-- Server Uptime Section -->
        <div class="section">
          <h2>⚡ Server Status History</h2>
          <div id="serverHistory" style="background: #F9FAFB; padding: 16px; border-radius: 8px;">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
              <div>
                <div style="font-size: 12px; color: #6B7280; font-weight: 600; margin-bottom: 8px;">Server Started</div>
                <div id="serverStartTime" style="font-size: 16px; color: #10B981; font-weight: bold;">-</div>
              </div>
              <div>
                <div style="font-size: 12px; color: #6B7280; font-weight: 600; margin-bottom: 8px;">Uptime</div>
                <div id="serverUptime" style="font-size: 16px; color: #3B82F6; font-weight: bold;">-</div>
              </div>
            </div>
          </div>
        </div>

        <!-- API Endpoints Section -->
        <div class="section">
          <h2>📡 Available API Endpoints</h2>
          <div class="api-grid">
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-get">GET</span>
              <span class="api-path">/api/status</span>
            </div>
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-get">GET</span>
              <span class="api-path">/api/users</span>
            </div>
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-get">GET</span>
              <span class="api-path">/api/messages</span>
            </div>
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-get">GET</span>
              <span class="api-path">/api/server/info</span>
            </div>
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-get">GET</span>
              <span class="api-path">/api/logs</span>
            </div>
            <div class="api-item">
              <span class="api-brace">{</span>
              <span class="api-method api-method-post">POST</span>
              <span class="api-path">/api/validate-username</span>
            </div>
          </div>
        </div>

        <!-- Realtime Server Logs -->
        <div class="section">
          <h2>📜 Realtime Server Logs</h2>
          <div id="logContainer" class="logs-container">⏳ Loading logs...</div>
        </div>
      </div>

      <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
      <script src="socket.io/socket.io.js"></script>
      <script>
        const socket = io();
        const usersList = document.getElementById('usersList');
        const logContainer = document.getElementById('logContainer');
        const totalMessages = document.getElementById('totalMessages');
        const totalUsers = document.getElementById('totalUsers');
        const currentHostEl = document.getElementById('currentHost');

        // Listen for dashboard updates via WebSocket
        socket.on('dashboardUpdate', (data) => {
          totalUsers.textContent = data.totalUsers;
          totalMessages.textContent = data.totalMessages;
          
          const hostName = data.currentHost || 'None';
          currentHostEl.textContent = hostName;
          
          // Adjust font size for host name
          if (hostName.length > 10) {
            currentHostEl.style.fontSize = '20px';
          } else if (hostName === 'None') {
            currentHostEl.style.fontSize = '36px';
          } else {
            currentHostEl.style.fontSize = '24px';
          }

          updateUsers();
          updateCharts();
          updateHostHistory();
        });

        // Auto-update stats every 2 seconds
        function updateStats() {
          fetch('/api/server/info')
            .then(r => r.json())
            .then(data => {
              totalMessages.textContent = data.totalMessages;
              totalUsers.textContent = data.totalConnections;
              // Update current host display
              const hostElement = document.getElementById('currentHost');
              if (hostElement) {
                hostElement.textContent = data.currentHost || 'None';
              }
            })
            .catch(err => console.error('Error fetching stats:', err));
        }

        // Fetch and display users
        function updateUsers() {
          fetch('/api/users')
            .then(r => r.json())
            .then(data => {
              if (data.users.length === 0) {
                usersList.innerHTML = '<div class="empty-state">No users connected yet</div>';
                return;
              }
              usersList.innerHTML = data.users.map(function(user) {
                return (
                  '<div class="user-item">' +
                    '<span class="user-name">' + escapeHtml(user.username) + '</span>' +
                    '<div class="user-info">' +
                      '<span class="user-time">' + new Date(user.joinedAt).toLocaleTimeString() + '</span>' +
                      '<div class="user-status-container">' +
                        (user.isHost ? '<span class="user-host">👑 Host</span>' : '') +
                        '<span class="user-status">🟢 Online</span>' +
                      '</div>' +
                    '</div>' +
                  '</div>'
                );
              }).join('');
            })
            .catch(err => console.error('Error fetching users:', err));
        }

        // Store chart data globally for hover detection
        let chartDataStore = {
          usersChart: null, // Will hold Chart.js instance
          messagesChart: null, // Will hold Chart.js instance
        };

        // Initialize a new chart or update an existing one
        function initializeOrUpdateChart(canvasId, data, label, color) {
          const canvas = document.getElementById(canvasId);
          if (!canvas) return;
          const ctx = canvas.getContext('2d');

          const chartLabels = data.map(p => new Date(p.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }));
          const chartData = data.map(p => p.count);

          // Create gradient
          const gradient = ctx.createLinearGradient(0, 0, 0, canvas.height);
          gradient.addColorStop(0, color + '33'); // 20% opacity
          gradient.addColorStop(1, color + '00'); // 0% opacity

          const chartConfig = {
            type: 'line',
            data: {
              labels: chartLabels,
              datasets: [{
                label: label,
                data: chartData,
                borderColor: color,
                backgroundColor: gradient,
                fill: true,
                tension: 0.4, // Makes the line curved
                pointBackgroundColor: color,
                pointBorderColor: '#FFFFFF',
                pointHoverBackgroundColor: '#FFFFFF',
                pointHoverBorderColor: color,
                pointRadius: 5,
                pointHoverRadius: 7,
                borderWidth: 2,
              }]
            },
            options: {
              responsive: true,
              maintainAspectRatio: false,
              scales: {
                y: {
                  beginAtZero: true,
                  grid: {
                    color: '#E5E7EB',
                    borderDash: [2, 4],
                  },
                  ticks: {
                    color: '#6B7280',
                    font: {
                      size: 10,
                    },
                    stepSize: 1,
                  }
                },
                x: {
                  grid: {
                    display: false,
                  },
                  ticks: {
                    color: '#9CA3AF',
                    font: {
                      size: 10,
                    },
                    maxRotation: 0,
                    minRotation: 0,
                  }
                }
              },
              plugins: {
                legend: {
                  display: false, // Hide legend
                },
                tooltip: {
                  enabled: true,
                  mode: 'index',
                  intersect: false,
                  backgroundColor: '#1F2937',
                  titleColor: '#FFFFFF',
                  bodyColor: '#FFFFFF',
                  borderColor: color,
                  borderWidth: 1,
                  padding: 10,
                  cornerRadius: 6,
                  displayColors: false,
                  callbacks: {
                    label: function(context) {
                      return label + ': ' + context.raw;
                    }
                  }
                }
              }
            }
          };

          // If chart instance exists, update it; otherwise, create it
          if (chartDataStore[canvasId]) {
            chartDataStore[canvasId].data.labels = chartLabels;
            chartDataStore[canvasId].data.datasets[0].data = chartData;
            chartDataStore[canvasId].update();
          } else {
            chartDataStore[canvasId] = new Chart(ctx, chartConfig);
          }
        }

        // Listen for user chart updates
        socket.on('userChartUpdate', (data) => {
          initializeOrUpdateChart('usersChart', data.userCountHistory, 'Connected Users', '#3B82F6');
          if (data.userCountHistory.length > 0) {
            const lastUserUpdate = new Date(data.userCountHistory[data.userCountHistory.length - 1].timestamp).toLocaleString();
            document.getElementById('usersChart-timestamp').textContent = 'Last updated: ' + lastUserUpdate;
          }
        });

        // Listen for message chart updates
        socket.on('messageChartUpdate', (data) => {
          initializeOrUpdateChart('messagesChart', data.messageCountHistory, 'Total Messages', '#FF8C42');
          if (data.messageCountHistory.length > 0) {
            const lastMessageUpdate = new Date(data.messageCountHistory[data.messageCountHistory.length - 1].timestamp).toLocaleString();
            document.getElementById('messagesChart-timestamp').textContent = 'Last updated: ' + lastMessageUpdate;
          }
        });

        // Update charts (initial load)
        function updateCharts() {
          fetch('/api/charts/history')
            .then(r => r.json())
            .then(data => {
              initializeOrUpdateChart('usersChart', data.userCountHistory, 'Connected Users', '#3B82F6');
              initializeOrUpdateChart('messagesChart', data.messageCountHistory, 'Total Messages', '#FF8C42');

              // Update server uptime
              const startTime = new Date(data.serverStartTime);
              document.getElementById('serverStartTime').textContent = startTime.toLocaleString();

              const uptime = Date.now() - data.serverStartTime;
              const hours = Math.floor(uptime / 3600000);
              const minutes = Math.floor((uptime % 3600000) / 60000);
              document.getElementById('serverUptime').textContent = '' + hours + 'h ' + minutes + 'm';
            })
            .catch(err => console.error('Error updating charts:', err));
        }

        // Update host history
        function updateHostHistory() {
          fetch('/api/charts/hosts')
            .then(r => r.json())
            .then(data => {
              const historyHtml = data.hostHistory.slice().reverse().slice(0, 20).map(function(entry) {
                const icon = entry.action === 'start' ? '🟢' : '🔴';
                const action = entry.action === 'start' ? 'became host' : 'left';
                const time = new Date(entry.timestamp).toLocaleTimeString();
                return (
                  '<div class="host-history-item">' +
                    '<span>' + icon + '</span>' +
                    '<span><strong>' + escapeHtml(entry.host) + '</strong> ' + action + '</span>' +
                    '<span style="margin-left: auto; color: #9CA3AF;">' + time + '</span>' +
                  '</div>'
                );
              }).join('');

              document.getElementById('hostHistory').innerHTML = historyHtml || '<div style="color: #9CA3AF; font-style: italic;">No host changes yet</div>';
            })
            .catch(err => console.error('Error updating host history:', err));
        }

        // Load initial data
        updateStats();
        updateUsers();
        updateCharts();
        updateHostHistory();

        // Update stats every 2 seconds
        setInterval(updateStats, 2000);
        setInterval(updateUsers, 3000);
        setInterval(updateHostHistory, 3000); // Update host history every 3 seconds

        // Fetch initial logs
        fetch('/api/logs')
          .then(r => r.json())
          .then(data => {
            logContainer.innerHTML = '';
            data.logs.forEach(log => addLogDisplay(log));
          });

        // Listen for new logs via websocket
        socket.on('serverLog', (logEntry) => {
          addLogDisplay(logEntry);
          logContainer.scrollTop = logContainer.scrollHeight;
        });

        function addLogDisplay(logEntry) {
          const time = new Date(logEntry.timestamp).toLocaleTimeString();
          const div = document.createElement('div');
          div.className = 'log-entry';
          div.innerHTML = '<span class="log-time">[' + time + ']</span> <span class="log-message">' + escapeHtml(logEntry.message) + '</span>';
          logContainer.appendChild(div);
        }

        function escapeHtml(text) {
          const map = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' };
          return text.replace(/[&<>"']/g, m => map[m]);
        }
      </script>
    </body>
    </html>
  `);
});

// WebSocket - Socket.io Events
io.on('connection', (socket) => {
  addLog(`[CONNECTION] New user connected: ${socket.id}`);

  // Handle user joining the chat
  socket.on('userJoined', (data) => {
    // Enforce lowercase on the username upon joining
    const username = data.username.toLowerCase();

    // Check if username is already in use
    const isUsernameTaken = Array.from(connectedUsers.values()).some(
      (user) => user.username === username
    );

    if (isUsernameTaken) {
      addLog(`[AUTH] Rejected duplicate username: ${username} (${socket.id})`);
      socket.emit('usernameTaken');
      socket.disconnect(true); // Force disconnect
      return;
    }

    const joinedAt = new Date().toISOString();

    connectedUsers.set(socket.id, { username, joinedAt });
    recordUserCount();

    // Check if this is the first user (host assignment)
    const wasNoHost = !currentHost;
    if (wasNoHost) {
      currentHost = socket.id;
      currentHostUsername = username;
      addLog(`[HOST] ${username} is now the host`);
      recordHostChange(username, 'start');
    }

    addLog(`[USER JOINED] ${username} (${socket.id})`);

    // Increment login counter untuk activity tracking
    currentMinuteLogins++;

    // Get list of all online users
    const onlineUsers = Array.from(connectedUsers.values()).map(u => u.username);

    // Send full chat history ONLY to the new user (not broadcast)
    // This ensures all users see all messages from the start
    socket.emit('chatHistory', {
      messages: chatMessages,
      host: currentHostUsername,
      timestamp: new Date().toISOString()
    });

    // Broadcast user joined event to all clients
    io.emit('userJoined', { username, timestamp: joinedAt });

    // Send updated online users list
    io.emit('onlineUsers', onlineUsers);

    // Emit dashboard update
    io.emit('dashboardUpdate', {
      totalUsers: connectedUsers.size,
      totalMessages: chatMessages.length,
      currentHost: currentHostUsername,
    });

    // ONLY emit hostChanged if there was no host before (first user joining)
    // This prevents spam when new users join when host already exists
    if (wasNoHost) {
      io.emit('hostChanged', {
        host: username,
        timestamp: joinedAt
      });
    }
  });

  // Listen for chat message events
  socket.on('chatMessage', (msg) => {
    addLog(`[MESSAGE] ${msg.sender}: ${msg.text.substring(0, 50)}...`);

    // Increment message counter untuk activity tracking
    currentMinuteMessages++;

    // Create message dengan unique ID dan timestamp dari server
    const messageWithId = {
      ...msg,
      id: generateUniqueMessageId(),
      timestamp: msg.timestamp || new Date().toISOString()
    };

    // Store message in history (limit to last 100 messages)
    chatMessages.push(messageWithId);
    if (chatMessages.length > 100) {
      chatMessages.shift();
    }

    recordMessageCount();

    // Broadcast message ke semua clients KECUALI sender (sender sudah punya message)
    socket.broadcast.emit('chatMessage', messageWithId);

    // Emit dashboard update
    io.emit('dashboardUpdate', {
      totalUsers: connectedUsers.size,
      totalMessages: chatMessages.length,
      currentHost: currentHostUsername,
    });
  });

  // Listen for typing indicator events
  socket.on('userTyping', (data) => {
    const { username, isTyping } = data;

    if (isTyping) {
      addLog(`[TYPING] ${username} is typing...`);
    }

    socket.broadcast.emit('userTyping', { username, isTyping });
  });

  // Handle user leaving the chat
  socket.on('userLeft', (data) => {
    const { username } = data;
    const wasHost = currentHost === socket.id;

    connectedUsers.delete(socket.id);
    addLog(`[USER LEFT] ${username} (${socket.id})`);
    recordUserCount();

    // Get updated list of online users
    const onlineUsers = Array.from(connectedUsers.values()).map(u => u.username);

    // Broadcast user left event to all clients
    io.emit('userLeft', { username });

    // Emit dashboard update
    io.emit('dashboardUpdate', {
      totalUsers: connectedUsers.size,
      totalMessages: chatMessages.length,
      currentHost: currentHostUsername,
    });

    // If host left, assign new host (first remaining user)
    if (wasHost) {
      recordHostChange(username, 'stop');
      const remainingUsers = Array.from(connectedUsers.keys());
      if (remainingUsers.length > 0) {
        currentHost = remainingUsers[0];
        const newHostData = connectedUsers.get(currentHost);
        currentHostUsername = newHostData.username;
        addLog(`[HOST CHANGED] ${newHostData.username} is now the host`);
        recordHostChange(newHostData.username, 'start');
        io.emit('hostChanged', {
          host: newHostData.username,
          timestamp: new Date().toISOString()
        });
      } else {
        currentHost = null;
        currentHostUsername = null;
        // Clear chat history when no host remains (all users have left)
        chatMessages.length = 0;
        addLog('[HOST] No users remaining, host cleared and chat history cleared');
        // Emit noHost event to all remaining clients to clear their chat
        io.emit('noHost');
      }
    }

    // Send updated online users list
    io.emit('onlineUsers', onlineUsers);
  });

  // Handle disconnection
  socket.on('disconnect', () => {
    const userData = connectedUsers.get(socket.id);
    if (!userData) {
      addLog(`[DISCONNECT] Unknown user (${socket.id})`);
      return;
    }

    const username = userData.username;
    const wasHost = currentHost === socket.id;

    connectedUsers.delete(socket.id);
    addLog(`[DISCONNECT] ${username} (${socket.id})`);
    recordUserCount();

    // Get updated list of online users
    const onlineUsers = Array.from(connectedUsers.values()).map(u => u.username);

    // Broadcast user left event
    io.emit('userLeft', { username });

    // If host disconnected, assign new host
    if (wasHost) {
      recordHostChange(username, 'stop');
      const remainingUsers = Array.from(connectedUsers.keys());
      if (remainingUsers.length > 0) {
        currentHost = remainingUsers[0];
        const newHostData = connectedUsers.get(currentHost);
        currentHostUsername = newHostData.username;
        addLog(`[HOST CHANGED] ${newHostData.username} is now the host`);
        recordHostChange(newHostData.username, 'start');
        io.emit('hostChanged', {
          host: newHostData.username,
          timestamp: new Date().toISOString()
        });
      } else {
        currentHost = null;
        currentHostUsername = null;
        addLog('[HOST] No users remaining, host cleared');
      }
    }

    // Emit dashboard update AFTER host logic is complete
    io.emit('dashboardUpdate', {
      totalUsers: connectedUsers.size,
      totalMessages: chatMessages.length,
      currentHost: currentHostUsername, // Use the correct, updated variable
    });

    // Send updated online users list
    io.emit('onlineUsers', onlineUsers);
  });

  // Handle any errors from the client
  socket.on('error', (error) => {
    addLog(`[ERROR] Socket error from ${socket.id}: ${error.message}`);
  });
});

// Start the server with error handling and port fallback
let PORT = process.env.PORT || 3000;
let isListening = false;

function startServer(port) {
  server.listen(port, () => {
    isListening = true;
    addLog(`[SERVER] ✓ Chat Server running on port ${port}`);
    addLog(`[SERVER] Dashboard: http://localhost:${port}`);
    addLog(`[SERVER] Socket.io: ws://localhost:${port}`);
    addLog(`[SERVER] Ready to accept connections`);
    addLog(`[SERVER] Uptime: ${Math.floor((Date.now() - serverStartTime) / 1000)}s`);
  });

  server.on('error', (err) => {
    if (err.code === 'EADDRINUSE') {
      addLog(`[SERVER] ⚠ Port ${port} is already in use, trying next port...`);
      // Try next port
      server.close();
      startServer(port + 1);
    } else {
      addLog(`[SERVER] ✗ Server error: ${err.message}`);
      console.error('Server error:', err);
    }
  });
}

// Start server with initial port
addLog(`[SERVER] Attempting to start server on port ${PORT}...`);
startServer(PORT);