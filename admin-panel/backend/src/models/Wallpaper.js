const mongoose = require('mongoose');

const WALLPAPER_CATEGORIES = [
  'Cars',
  'Drivers',
  'Teams',
  'Circuits',
  'Minimal',
  'Race Moments',
];

const wallpaperSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
      maxlength: [100, 'Title cannot exceed 100 characters'],
    },
    category: {
      type: String,
      enum: WALLPAPER_CATEGORIES,
      default: 'Cars',
      index: true,
    },
    deviceType: {
      type: String,
      enum: ['mobile', 'pc'],
      default: 'mobile',
      index: true,
    },
    team: {
      type: String,
      trim: true,
      maxlength: [60, 'Team name cannot exceed 60 characters'],
      default: '',
    },
    imageUrl: {
      type: String,
      required: [true, 'Image URL is required'],
    },
    thumbnailUrl: {
      type: String,
      required: [true, 'Thumbnail URL is required'],
    },
    imagePublicId: {
      type: String,
      required: [true, 'Cloudinary publicId is required'],
    },
    width: {
      type: Number,
      default: 0,
    },
    height: {
      type: Number,
      default: 0,
    },
    format: {
      type: String,
      default: 'jpg',
    },
    bytes: {
      type: Number,
      default: 0,
    },
    downloads: {
      type: Number,
      default: 0,
    },
    isFeatured: {
      type: Boolean,
      default: false,
      index: true,
    },
    isPublished: {
      type: Boolean,
      default: true,
      index: true,
    },
    uploadedBy: {
      type: String,
      default: 'admin',
    },
  },
  {
    timestamps: true,
  }
);

wallpaperSchema.index({ isPublished: 1, deviceType: 1, createdAt: -1 });
wallpaperSchema.index({ isPublished: 1, isFeatured: -1, createdAt: -1 });
wallpaperSchema.index({ category: 1, isPublished: 1, createdAt: -1 });

module.exports = mongoose.model('Wallpaper', wallpaperSchema);
module.exports.WALLPAPER_CATEGORIES = WALLPAPER_CATEGORIES;
