const crypto = require('crypto');
const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/authMiddleware');
const ScheduledNotification = require('../models/ScheduledNotification');
const Notification = require('../models/Notification');
const { sendNotification } = require('../services/fcmService');
const { getActiveSeasonYear, syncSeasonSchedule } = require('../services/scheduleSyncService');

const ALLOWED_ROUTES = new Set([
  '/home',
  '/news',
  '/race',
  '/standings',
  '/paddock',
  '/schedule',
  '/news/detail',
]);

const isValidHttpUrl = (val) => {
  if (!val) return true;
  try {
    const parsed = new URL(val);
    return parsed.protocol === 'http:' || parsed.protocol === 'https:';
  } catch {
    return false;
  }
};

// Constant-time secret check for external cron trigger (e.g. cron-job.org)
const cronAuthMiddleware = (req, res, next) => {
  const configured = process.env.CRON_SECRET;
  if (!configured) {
    return res.status(503).json({
      error: 'CRON_SECRET is not configured on the server',
    });
  }

  const headerSecret = req.headers['x-cron-secret'];
  const authHeader = req.headers.authorization;
  const bearerSecret =
    authHeader && authHeader.startsWith('Bearer ')
      ? authHeader.slice(7).trim()
      : null;

  const candidate = String(headerSecret || bearerSecret || '');
  const a = Buffer.from(candidate);
  const b = Buffer.from(configured);
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
    return res.status(401).json({ error: 'Unauthorized: Invalid cron secret' });
  }
  next();
};

const dispatchScheduledItem = async (item, triggeredBy = 'scheduler') => {
  try {
    const fcmResult = await sendNotification({
      title: item.title,
      body: item.body,
      imageUrl: item.imageUrl || undefined,
      navigationRoute: item.navigationRoute || '/schedule',
      target: 'all',
    });

    const now = new Date();
    item.status = 'sent';
    item.fcmMessageId = fcmResult.messageId;
    item.errorMessage = null;
    item.sentAt = now;
    item.sentBy = triggeredBy;
    await item.save();

    await Notification.create({
      title: item.title,
      body: item.body,
      imageUrl: item.imageUrl || null,
      navigationRoute: item.navigationRoute || '/schedule',
      type: item.source === 'openf1' ? 'race_alert' : 'manual',
      target: 'all',
      status: 'sent',
      recipientCount: fcmResult.recipientCount,
      fcmMessageId: fcmResult.messageId,
      sentBy: triggeredBy,
    });

    return { ok: true, messageId: fcmResult.messageId };
  } catch (err) {
    item.status = 'failed';
    item.errorMessage = err.message;
    await item.save();

    await Notification.create({
      title: item.title,
      body: item.body,
      imageUrl: item.imageUrl || null,
      navigationRoute: item.navigationRoute || '/schedule',
      type: item.source === 'openf1' ? 'race_alert' : 'manual',
      target: 'all',
      status: 'failed',
      errorMessage: err.message,
      sentBy: triggeredBy,
    });

    return { ok: false, error: err.message };
  }
};

/**
 * Shared atomic processor called by BOTH:
 *  - Built-in 60-second background ticker (in index.js)
 *  - Optional external webhook POST /api/scheduled-notifications/process
 *
 * Uses atomic MongoDB locking so concurrent triggers can never double-send.
 */
let isProcessing = false;

const processDueScheduledNotifications = async () => {
  if (isProcessing) {
    return {
      ok: true,
      skippedOverlap: true,
      processed: 0,
      recoveredStuck: 0,
      skippedStale: 0,
      results: [],
      timestamp: new Date().toISOString(),
    };
  }

  isProcessing = true;
  try {
    const now = new Date();
    const lateCutoff = new Date(now.getTime() - 30 * 60 * 1000);
    const stuckCutoff = new Date(now.getTime() - 5 * 60 * 1000);

    // 1. Recover any items left stuck in 'sending' (>5 min old, e.g. server restart mid-send)
    //    Mark as 'failed' (never 'pending') so users never receive a duplicate blast.
    const recoveredResult = await ScheduledNotification.updateMany(
      { status: 'sending', updatedAt: { $lt: stuckCutoff } },
      {
        $set: {
          status: 'failed',
          errorMessage: 'Interrupted while sending; verify FCM before retrying',
        },
      }
    );

    // 2. Mark stale overdue alerts (> 30 min late) as skipped so outages never spam old sessions
    const skippedResult = await ScheduledNotification.updateMany(
      { status: 'pending', scheduledFor: { $lt: lateCutoff } },
      {
        $set: {
          status: 'skipped',
          errorMessage: 'Missed send window (>30m late)',
        },
      }
    );

    // 3. Atomically claim and send due alerts (up to 10 per tick)
    const results = [];
    for (let i = 0; i < 10; i++) {
      const item = await ScheduledNotification.findOneAndUpdate(
        {
          status: 'pending',
          scheduledFor: { $lte: now, $gte: lateCutoff },
        },
        { $set: { status: 'sending' } },
        { new: true, sort: { scheduledFor: 1 } }
      );
      if (!item) break;

      const outcome = await dispatchScheduledItem(item, 'scheduler');
      results.push({ id: item._id, title: item.title, ...outcome });
    }

    return {
      ok: true,
      processed: results.length,
      recoveredStuck: recoveredResult.modifiedCount || 0,
      skippedStale: skippedResult.modifiedCount || 0,
      results,
      timestamp: now.toISOString(),
    };
  } finally {
    isProcessing = false;
  }
};

/**
 * POST /api/scheduled-notifications/process
 * Optional external webhook (e.g. cron-job.org, protected by CRON_SECRET).
 */
router.post('/process', cronAuthMiddleware, async (req, res) => {
  try {
    const summary = await processDueScheduledNotifications();
    res.json(summary);
  } catch (error) {
    console.error('Scheduled processor error:', error.message);
    res.status(500).json({ error: error.message });
  }
});

/**
 * POST /api/scheduled-notifications/sync-cron
 * Optional daily refresh endpoint for cron-job.org (protected by CRON_SECRET).
 */
router.post('/sync-cron', cronAuthMiddleware, async (req, res) => {
  try {
    const year = Number(req.body?.year) || getActiveSeasonYear();
    const leadMinutes =
      req.body?.leadMinutes === undefined || req.body?.leadMinutes === null || req.body?.leadMinutes === ''
        ? 10
        : Number(req.body.leadMinutes);
    const summary = await syncSeasonSchedule({ year, leadMinutes, createdBy: 'cron-sync' });
    res.json({ ok: true, ...summary });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ─── All routes below require Admin Firebase ID token ─────────────────────────
router.use(authMiddleware);

/**
 * GET /api/scheduled-notifications
 * List scheduled notifications with filters + summary stats
 */
router.get('/', async (req, res) => {
  try {
    const status = req.query.status;
    const search = (req.query.search || '').trim();
    const page = Math.max(1, parseInt(req.query.page, 10) || 1);
    const limit = Math.min(Math.max(1, parseInt(req.query.limit, 10) || 50), 200);
    const skip = (page - 1) * limit;

    const filter = {};
    if (status && status !== 'all') {
      filter.status = status;
    }
    if (search) {
      const escaped = search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      filter.$or = [
        { title: { $regex: escaped, $options: 'i' } },
        { body: { $regex: escaped, $options: 'i' } },
        { meetingName: { $regex: escaped, $options: 'i' } },
        { sessionName: { $regex: escaped, $options: 'i' } },
      ];
    }

    const sort =
      status === 'sent' || status === 'failed' || status === 'skipped'
        ? { scheduledFor: -1 }
        : { scheduledFor: 1 };

    const [items, total, countsAgg, nextAlert] = await Promise.all([
      ScheduledNotification.find(filter).sort(sort).skip(skip).limit(limit).lean(),
      ScheduledNotification.countDocuments(filter),
      ScheduledNotification.aggregate([
        { $group: { _id: '$status', count: { $sum: 1 } } },
      ]),
      ScheduledNotification.findOne({
        status: 'pending',
        scheduledFor: { $gte: new Date(Date.now() - 30 * 60 * 1000) },
      })
        .sort({ scheduledFor: 1 })
        .lean(),
    ]);

    const counts = {
      pending: 0,
      sending: 0,
      sent: 0,
      failed: 0,
      paused: 0,
      skipped: 0,
    };
    for (const c of countsAgg) {
      if (c._id in counts) counts[c._id] = c.count;
    }

    res.json({
      items,
      stats: { ...counts, total: Object.values(counts).reduce((a, b) => a + b, 0) },
      nextAlert,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit) || 1,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch scheduled notifications' });
  }
});

/**
 * POST /api/scheduled-notifications/sync
 * Admin trigger to pull/refresh season race alerts from OpenF1
 */
router.post('/sync', async (req, res) => {
  try {
    const year = Number(req.body?.year) || getActiveSeasonYear();
    const leadMinutes =
      req.body?.leadMinutes === undefined || req.body?.leadMinutes === null || req.body?.leadMinutes === ''
        ? 10
        : Number(req.body.leadMinutes);

    if (year < 2024 || year > 2035) {
      return res.status(400).json({ error: 'Year must be between 2024 and 2035' });
    }
    if (!Number.isFinite(leadMinutes) || leadMinutes < 0 || leadMinutes > 1440) {
      return res.status(400).json({ error: 'leadMinutes must be between 0 and 1440' });
    }

    const summary = await syncSeasonSchedule({
      year,
      leadMinutes,
      createdBy: req.user?.email || 'admin',
    });

    res.json({ ok: true, ...summary });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * POST /api/scheduled-notifications
 * Create a manual scheduled notification
 */
router.post('/', async (req, res) => {
  try {
    const title = String(req.body?.title || '').trim();
    const body = String(req.body?.body || '').trim();
    const scheduledFor = new Date(req.body?.scheduledFor);
    const navigationRoute = ALLOWED_ROUTES.has(req.body?.navigationRoute)
      ? req.body.navigationRoute
      : '/home';
    const imageUrl = req.body?.imageUrl ? String(req.body.imageUrl).trim() : null;
    const status = req.body?.status === 'paused' ? 'paused' : 'pending';

    if (!title || title.length > 100) {
      return res.status(400).json({ error: 'Title is required (max 100 chars)' });
    }
    if (!body || body.length > 500) {
      return res.status(400).json({ error: 'Body is required (max 500 chars)' });
    }
    if (!isValidHttpUrl(imageUrl)) {
      return res.status(400).json({ error: 'imageUrl must be a valid http(s) URL' });
    }
    if (Number.isNaN(scheduledFor.getTime())) {
      return res.status(400).json({ error: 'Valid scheduledFor date/time is required' });
    }

    const item = await ScheduledNotification.create({
      title,
      body,
      imageUrl,
      navigationRoute,
      source: 'manual',
      scheduledFor,
      status,
      isCustomized: true,
      isTimeCustomized: true,
      sentBy: req.user?.email || 'admin',
    });

    res.status(201).json({ item });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

/**
 * PUT /api/scheduled-notifications/:id
 * Edit an existing scheduled notification (title, body, time, route, image, status)
 */
router.put('/:id', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    const item = await ScheduledNotification.findById(req.params.id);
    if (!item) return res.status(404).json({ error: 'Scheduled notification not found' });
    if (item.status === 'sending') {
      return res.status(409).json({ error: 'Cannot edit while notification is actively sending' });
    }

    if (req.body.title !== undefined) {
      const t = String(req.body.title).trim();
      if (!t || t.length > 100) return res.status(400).json({ error: 'Title is required (max 100 chars)' });
      item.title = t;
      item.isCustomized = true;
    }

    if (req.body.body !== undefined) {
      const b = String(req.body.body).trim();
      if (!b || b.length > 500) return res.status(400).json({ error: 'Body is required (max 500 chars)' });
      item.body = b;
      item.isCustomized = true;
    }

    if (req.body.imageUrl !== undefined) {
      const url = req.body.imageUrl ? String(req.body.imageUrl).trim() : null;
      if (!isValidHttpUrl(url)) {
        return res.status(400).json({ error: 'imageUrl must be a valid http(s) URL' });
      }
      item.imageUrl = url;
      item.isCustomized = true;
    }

    if (req.body.navigationRoute !== undefined) {
      if (!ALLOWED_ROUTES.has(req.body.navigationRoute)) {
        return res.status(400).json({ error: 'Invalid navigationRoute' });
      }
      item.navigationRoute = req.body.navigationRoute;
      item.isCustomized = true;
    }

    let leadMinutesApplied = false;
    if (req.body.leadMinutes !== undefined && item.sessionStartUtc) {
      const lm = Number(req.body.leadMinutes);
      if (!Number.isFinite(lm) || lm < 0 || lm > 1440) {
        return res.status(400).json({ error: 'leadMinutes must be between 0 and 1440' });
      }
      item.leadMinutes = Math.round(lm);
      const expected = new Date(item.sessionStartUtc.getTime() - item.leadMinutes * 60 * 1000);
      if (req.body.scheduledFor === undefined) {
        item.scheduledFor = expected;
        item.isTimeCustomized = false;
      } else {
        const provided = new Date(req.body.scheduledFor);
        if (Number.isNaN(provided.getTime())) {
          return res.status(400).json({ error: 'Invalid scheduledFor date/time' });
        }
        item.scheduledFor = provided;
        // Allow minute-level rounding tolerance (60s)
        item.isTimeCustomized = Math.abs(provided.getTime() - expected.getTime()) > 60000;
      }
      item.isCustomized = true;
      leadMinutesApplied = true;
    }

    if (!leadMinutesApplied && req.body.scheduledFor !== undefined) {
      const d = new Date(req.body.scheduledFor);
      if (Number.isNaN(d.getTime())) {
        return res.status(400).json({ error: 'Invalid scheduledFor date/time' });
      }
      item.scheduledFor = d;
      item.isCustomized = true;
      item.isTimeCustomized = true;
    }

    if (req.body.status !== undefined) {
      if (!['pending', 'paused', 'skipped'].includes(req.body.status)) {
        return res.status(400).json({ error: 'Status can only be set to pending, paused, or skipped' });
      }
      item.status = req.body.status;
      if (req.body.status === 'pending') {
        item.errorMessage = null;
      }
    }

    await item.save();
    res.json({ item });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

/**
 * POST /api/scheduled-notifications/:id/send-now
 * Immediately dispatch a scheduled notification (atomically guarded against cron races)
 */
router.post('/:id/send-now', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    const item = await ScheduledNotification.findOneAndUpdate(
      { _id: req.params.id, status: { $ne: 'sending' } },
      { $set: { status: 'sending' } },
      { new: true }
    );
    if (!item) {
      const exists = await ScheduledNotification.exists({ _id: req.params.id });
      if (!exists) return res.status(404).json({ error: 'Scheduled notification not found' });
      return res.status(409).json({ error: 'Notification is already being sent' });
    }

    const outcome = await dispatchScheduledItem(item, req.user?.email || 'admin');
    if (!outcome.ok) {
      return res.status(500).json({ error: outcome.error, item });
    }

    res.json({ ok: true, item, fcmMessageId: outcome.messageId });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * DELETE /api/scheduled-notifications/:id
 */
router.delete('/:id', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }
    const deleted = await ScheduledNotification.findOneAndDelete({
      _id: req.params.id,
      status: { $ne: 'sending' },
    });
    if (!deleted) {
      const exists = await ScheduledNotification.exists({ _id: req.params.id });
      if (!exists) return res.status(404).json({ error: 'Scheduled notification not found' });
      return res.status(409).json({ error: 'Cannot delete while notification is actively sending' });
    }
    res.json({ ok: true, message: 'Scheduled notification deleted' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete scheduled notification' });
  }
});

module.exports = router;
module.exports.processDueScheduledNotifications = processDueScheduledNotifications;
