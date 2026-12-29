const mongoose = require('mongoose');

const scheduledNotificationSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
      maxlength: [100, 'Title cannot exceed 100 characters'],
    },
    body: {
      type: String,
      required: [true, 'Body is required'],
      trim: true,
      maxlength: [500, 'Body cannot exceed 500 characters'],
    },
    imageUrl: {
      type: String,
      default: null,
    },
    navigationRoute: {
      type: String,
      enum: ['/home', '/news', '/race', '/standings', '/paddock', '/schedule', '/news/detail'],
      default: '/schedule',
    },
    // Optional OpenF1 metadata (null for manual custom schedules)
    source: {
      type: String,
      enum: ['openf1', 'manual'],
      default: 'manual',
    },
    season: {
      type: Number,
      default: null,
      index: true,
    },
    meetingKey: {
      type: Number,
      default: null,
    },
    meetingName: {
      type: String,
      default: null,
    },
    circuitName: {
      type: String,
      default: null,
    },
    sessionKey: {
      type: Number,
      default: null,
    },
    sessionName: {
      type: String,
      default: null,
    },
    sessionType: {
      type: String,
      default: null,
    },
    sessionStartUtc: {
      type: Date,
      default: null,
    },
    leadMinutes: {
      type: Number,
      default: 10,
      min: 0,
      max: 1440,
    },
    // Exact UTC time when the push notification will fire
    scheduledFor: {
      type: Date,
      required: [true, 'scheduledFor timestamp is required'],
      index: true,
    },
    // Set true when admin edits title/body so OpenF1 re-syncs keep custom text
    isCustomized: {
      type: Boolean,
      default: false,
    },
    // Set true only when admin manually sets an exact custom scheduledFor timestamp
    isTimeCustomized: {
      type: Boolean,
      default: false,
    },
    status: {
      type: String,
      enum: ['pending', 'sending', 'sent', 'failed', 'paused', 'skipped'],
      default: 'pending',
      index: true,
    },
    fcmMessageId: {
      type: String,
      default: null,
    },
    errorMessage: {
      type: String,
      default: null,
    },
    sentAt: {
      type: Date,
      default: null,
    },
    sentBy: {
      type: String,
      default: 'scheduler',
    },
  },
  {
    timestamps: true,
  }
);

scheduledNotificationSchema.index({ status: 1, scheduledFor: 1 });
scheduledNotificationSchema.index(
  { sessionKey: 1 },
  { unique: true, sparse: true }
);

module.exports = mongoose.model('ScheduledNotification', scheduledNotificationSchema);
