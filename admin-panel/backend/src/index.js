require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');

// ─── Route Imports ───────────────────────────────────────────────────────────
const authRoutes = require('./routes/auth');
const newsRoutes = require('./routes/news');
const notificationRoutes = require('./routes/notifications');
const scheduledNotificationRoutes = require('./routes/scheduledNotifications');
const { processDueScheduledNotifications } = scheduledNotificationRoutes;
const { getActiveSeasonYear, syncSeasonSchedule } = require('./services/scheduleSyncService');
const wallpaperRoutes = require('./routes/wallpapers');
const userRoutes = require('./routes/users');
const uploadRoutes = require('./routes/upload');

// ─── App Setup ───────────────────────────────────────────────────────────────
const app = express();
const PORT = process.env.PORT || 5000;

// Render sits behind a reverse proxy — required so req.ip and express-rate-limit work properly
app.set('trust proxy', 1);

// ─── Security Middleware ──────────────────────────────────────────────────────
app.use(helmet());

// ─── CORS ─────────────────────────────────────────────────────────────────────
// Restrict to known frontend origins only — never use wildcard with credentials.
const allowedOrigins = (process.env.FRONTEND_URL || 'http://localhost:5173,https://f1-hub-rho-wheat.vercel.app')
  .split(',')
  .map((o) => o.trim().replace(/\/+$/, ''))
  .filter(Boolean);

app.use(
  cors({
    origin: (origin, callback) => {
      // Allow requests with no origin (e.g. mobile apps, curl, Postman in dev)
      if (!origin) return callback(null, true);
      const normalized = origin.replace(/\/+$/, '');
      if (allowedOrigins.includes(normalized)) return callback(null, true);
      callback(new Error(`CORS: Origin '${origin}' not allowed`));
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);

// Health check endpoints (registered BEFORE rate limiters so UptimeRobot never gets 429 or 404)
const healthPayload = () => ({
  status: 'ok',
  service: 'BOX BOX Admin API',
  timestamp: new Date().toISOString(),
  mongo: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected',
  uptimeSeconds: Math.round(process.uptime()),
  scheduler: schedulerState,
});
app.get('/', (req, res) => res.json(healthPayload()));
app.get('/api/health', (req, res) => res.json(healthPayload()));

// ─── Rate Limiting ─────────────────────────────────────────────────────────────
// Global limiter — applied to all /api routes (skip /health for monitors)
const globalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 200,
  standardHeaders: true,
  legacyHeaders: false,
  skip: (req) => req.path === '/health',
  message: { error: 'Too many requests, please try again later.' },
});
app.use('/api/', globalLimiter);

// Stricter limiter for public-facing, unauthenticated endpoints
const publicLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 200, // Increased from 30 — mobile app makes multiple concurrent requests
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many requests, please try again later.' },
  keyGenerator: (req) => req.ip,
});
app.set('publicLimiter', publicLimiter);

// ─── Body Parsing ─────────────────────────────────────────────────────────────
// Reduced from 10mb — news articles should never be larger than 2mb
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));

// ─── Logging ──────────────────────────────────────────────────────────────────
if (process.env.NODE_ENV !== 'production') {
  app.use(morgan('dev'));
}

// ─── Built-in Bulletproof Scheduler ──────────────────────────────────────────
// Runs every 60s (kept awake by UptimeRobot / always-on hosting).
// Uses atomic MongoDB locks so it is 100% safe even if cron-job.org also pings.
const schedulerState = {
  active: false,
  lastTickAt: null,
  lastError: null,
  lastDailySyncAt: null,
};
let tickInterval = null;
let dailySyncInterval = null;

const runSchedulerTick = async () => {
  if (mongoose.connection.readyState !== 1) return;
  try {
    const res = await processDueScheduledNotifications();
    schedulerState.lastTickAt = new Date().toISOString();
    schedulerState.lastError = null;
    if (res.processed > 0 || res.recoveredStuck > 0 || res.skippedStale > 0) {
      console.log(
        `⏰ Scheduler tick: sent=${res.processed}, recovered=${res.recoveredStuck}, skipped=${res.skippedStale}`
      );
    }
  } catch (err) {
    schedulerState.lastError = err.message;
    console.error('❌ Scheduler tick error:', err.message);
  }
};

const runDailyScheduleSync = async () => {
  if (mongoose.connection.readyState !== 1) return;
  try {
    const year = getActiveSeasonYear();
    const summary = await syncSeasonSchedule({ year, leadMinutes: 10, createdBy: 'auto-sync' });
    schedulerState.lastDailySyncAt = new Date().toISOString();
    console.log(
      `📅 Auto-synced ${summary.year} schedule: +${summary.created} created, ${summary.updated} updated, ${summary.skipped} unchanged`
    );
  } catch (err) {
    console.error('❌ Auto schedule sync error:', err.message);
  }
};

const startInternalScheduler = () => {
  if (tickInterval) return;
  schedulerState.active = true;

  // Catch up 10s after boot, then check every 60s
  setTimeout(runSchedulerTick, 10 * 1000).unref();
  tickInterval = setInterval(runSchedulerTick, 60 * 1000);
  tickInterval.unref();

  // Auto-sync season schedule 90s after boot, then every 24h
  setTimeout(runDailyScheduleSync, 90 * 1000).unref();
  dailySyncInterval = setInterval(runDailyScheduleSync, 24 * 60 * 60 * 1000);
  dailySyncInterval.unref();

  console.log('⏰ Built-in scheduler started (60s alert check + 24h OpenF1 auto-sync)');
};

// ─── MongoDB Connection (with transient retry) ───────────────────────────────
const connectDB = async (attempt = 1) => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI, {
      serverSelectionTimeoutMS: 10000,
    });
    console.log(`✅ MongoDB connected: ${conn.connection.host}`);
    startInternalScheduler();
  } catch (error) {
    console.error(`❌ MongoDB connection error (attempt ${attempt}/5):`, error.message);
    if (attempt < 5) {
      setTimeout(() => connectDB(attempt + 1), 5000);
    } else {
      process.exit(1);
    }
  }
};
connectDB();

// ─── Routes ───────────────────────────────────────────────────────────────────
app.use('/api/auth', authRoutes);
app.use('/api/news', newsRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/scheduled-notifications', scheduledNotificationRoutes);
app.use('/api/wallpapers', wallpaperRoutes);
app.use('/api/users', userRoutes);
app.use('/api/upload', uploadRoutes);

// ─── 404 Handler ─────────────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

// ─── Global Error Handler ─────────────────────────────────────────────────────
app.use((err, req, res, next) => {
  // Handle CORS errors gracefully
  if (err.message && err.message.startsWith('CORS:')) {
    return res.status(403).json({ error: err.message });
  }
  // Handle Multer upload errors cleanly with 400
  if (err.code === 'LIMIT_FILE_SIZE') {
    const isWallpaper = req.originalUrl?.startsWith('/api/wallpapers');
    return res.status(400).json({
      error: isWallpaper ? 'Wallpaper must be under 10 MB' : 'Image must be under 5 MB',
    });
  }
  if (err.code === 'LIMIT_UNEXPECTED_FILE' || err.message?.startsWith('Invalid file type:')) {
    return res.status(400).json({ error: err.message });
  }
  console.error('❌ Error:', err.stack);
  res.status(err.status || 500).json({
    error: err.message || 'Internal Server Error',
    // Only expose stack trace in development
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
});

// ─── Start Server ─────────────────────────────────────────────────────────────
const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🏎️  BOX BOX Admin API running on http://localhost:${PORT}`);
  console.log(`📊 Environment: ${process.env.NODE_ENV}`);
  console.log(`🔒 CORS allowed origins: ${allowedOrigins.join(', ')}`);
  console.log(`─────────────────────────────────────────\n`);
});

process.on('unhandledRejection', (reason) => {
  console.error('❌ Unhandled Promise Rejection:', reason);
});
process.on('uncaughtException', (err) => {
  console.error('❌ Uncaught Exception:', err);
});

const shutdown = () => {
  if (tickInterval) clearInterval(tickInterval);
  if (dailySyncInterval) clearInterval(dailySyncInterval);
  server.close(() => process.exit(0));
};
process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);

module.exports = app;
