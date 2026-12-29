const express = require('express');
const router = express.Router();
const multer = require('multer');
const { authMiddleware } = require('../middleware/authMiddleware');
const Wallpaper = require('../models/Wallpaper');
const { WALLPAPER_CATEGORIES } = Wallpaper;
const {
  uploadWallpaperToCloudinary,
  deleteFromCloudinary,
} = require('../services/cloudinaryService');

const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
]);

// Dedicated multer config allowing high-res wallpapers up to 10 MB
const uploadWallpaper = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 10 * 1024 * 1024, // 10 MB max
    files: 1,
  },
  fileFilter: (req, file, cb) => {
    if (ALLOWED_MIME_TYPES.has(file.mimetype)) {
      cb(null, true);
    } else {
      cb(
        new Error(
          `Invalid file type: ${file.mimetype}. Allowed types: jpeg, png, webp`
        ),
        false
      );
    }
  },
});

const escapeRegex = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

/**
 * GET /api/wallpapers/public
 * Public endpoint for the Flutter app gallery.
 * Projects only safe public fields (strips imagePublicId / uploadedBy).
 */
router.get('/public', async (req, res) => {
  try {
    const page = Math.max(1, parseInt(req.query.page, 10) || 1);
    const limit = Math.min(Math.max(1, parseInt(req.query.limit, 10) || 40), 100);
    const skip = (page - 1) * limit;
    const category = String(req.query.category || '').trim();
    const deviceType = String(req.query.deviceType || '').trim().toLowerCase();
    const sortMode = String(req.query.sort || '').trim().toLowerCase();
    const search = String(req.query.search || '').trim();

    const filter = { isPublished: true };
    if (category && category.toLowerCase() !== 'all' && category.toLowerCase() !== 'newest' && WALLPAPER_CATEGORIES.includes(category)) {
      filter.category = category;
    }
    if (deviceType === 'mobile' || deviceType === 'pc') {
      filter.deviceType = deviceType;
    }
    if (search) {
      const escaped = escapeRegex(search);
      filter.$or = [
        { title: { $regex: escaped, $options: 'i' } },
        { team: { $regex: escaped, $options: 'i' } },
        { category: { $regex: escaped, $options: 'i' } },
      ];
    }

    const sort =
      sortMode === 'downloads'
        ? { downloads: -1, createdAt: -1 }
        : sortMode === 'newest' || category.toLowerCase() === 'newest'
        ? { createdAt: -1 }
        : { isFeatured: -1, createdAt: -1 };

    const [wallpapers, total] = await Promise.all([
      Wallpaper.find(filter)
        .select('_id title category deviceType team imageUrl thumbnailUrl width height format bytes downloads isFeatured createdAt')
        .sort(sort)
        .skip(skip)
        .limit(limit)
        .lean(),
      Wallpaper.countDocuments(filter),
    ]);

    res.json({
      wallpapers,
      categories: WALLPAPER_CATEGORIES,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit) || 1,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch wallpapers' });
  }
});

/**
 * POST /api/wallpapers/:id/download
 * Public endpoint to increment download counter when a user saves a wallpaper.
 */
router.post('/:id/download', (req, res, next) => {
  const limiter = req.app.get('publicLimiter');
  if (limiter) return limiter(req, res, next);
  next();
}, async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid wallpaper ID format' });
    }
    const updated = await Wallpaper.findOneAndUpdate(
      { _id: req.params.id, isPublished: true },
      { $inc: { downloads: 1 } },
      { new: true, select: 'downloads' }
    ).lean();
    if (!updated) return res.status(404).json({ error: 'Wallpaper not found' });
    res.json({ ok: true, downloads: updated.downloads });
  } catch (error) {
    res.status(500).json({ error: 'Failed to record download' });
  }
});

// ─── All routes below require Admin authentication ───────────────────────────
router.use(authMiddleware);

/**
 * GET /api/wallpapers
 * Admin listing with stats (total, published, featured, totalDownloads)
 */
router.get('/', async (req, res) => {
  try {
    const page = Math.max(1, parseInt(req.query.page, 10) || 1);
    const limit = Math.min(Math.max(1, parseInt(req.query.limit, 10) || 40), 100);
    const skip = (page - 1) * limit;
    const category = String(req.query.category || '').trim();
    const deviceType = String(req.query.deviceType || '').trim().toLowerCase();
    const search = String(req.query.search || '').trim();

    const filter = {};
    if (category && category.toLowerCase() !== 'all') {
      filter.category = category;
    }
    if (deviceType === 'mobile' || deviceType === 'pc') {
      filter.deviceType = deviceType;
    }
    if (search) {
      const escaped = escapeRegex(search);
      filter.$or = [
        { title: { $regex: escaped, $options: 'i' } },
        { team: { $regex: escaped, $options: 'i' } },
      ];
    }

    const [wallpapers, total, statsAgg] = await Promise.all([
      Wallpaper.find(filter).sort({ createdAt: -1 }).skip(skip).limit(limit).lean(),
      Wallpaper.countDocuments(filter),
      Wallpaper.aggregate([
        {
          $group: {
            _id: null,
            total: { $sum: 1 },
            published: { $sum: { $cond: ['$isPublished', 1, 0] } },
            featured: { $sum: { $cond: ['$isFeatured', 1, 0] } },
            totalDownloads: { $sum: '$downloads' },
            totalBytes: { $sum: '$bytes' },
          },
        },
      ]),
    ]);

    const s = statsAgg[0] || {
      total: 0,
      published: 0,
      featured: 0,
      totalDownloads: 0,
      totalBytes: 0,
    };

    res.json({
      wallpapers,
      categories: WALLPAPER_CATEGORIES,
      stats: s,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit) || 1,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch wallpapers' });
  }
});

/**
 * POST /api/wallpapers
 * Upload a high-resolution wallpaper directly to Cloudinary (boxbox/wallpapers)
 */
router.post('/', uploadWallpaper.single('image'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'Wallpaper image file is required' });
    }

    const title = String(req.body?.title || '').trim();
    const category = WALLPAPER_CATEGORIES.includes(req.body?.category)
      ? req.body.category
      : 'Cars';
    const team = String(req.body?.team || '').trim().slice(0, 60);
    const isFeatured =
      req.body?.isFeatured === true || req.body?.isFeatured === 'true';
    const isPublished =
      req.body?.isPublished === undefined
        ? true
        : req.body.isPublished === true || req.body.isPublished === 'true';

    if (!title || title.length > 100) {
      return res.status(400).json({ error: 'Title is required (max 100 chars)' });
    }

    const uploaded = await uploadWallpaperToCloudinary(
      req.file.buffer,
      'boxbox/wallpapers'
    );

    const rawDevice = String(req.body?.deviceType || '').trim().toLowerCase();
    const deviceType =
      rawDevice === 'pc' || rawDevice === 'mobile'
        ? rawDevice
        : uploaded.width > uploaded.height
        ? 'pc'
        : 'mobile';

    const wallpaper = await Wallpaper.create({
      title,
      category,
      deviceType,
      team,
      imageUrl: uploaded.url,
      thumbnailUrl: uploaded.thumbnailUrl,
      imagePublicId: uploaded.publicId,
      width: uploaded.width,
      height: uploaded.height,
      format: uploaded.format,
      bytes: uploaded.bytes,
      isFeatured,
      isPublished,
      uploadedBy: req.user?.email || 'admin',
    });

    res.status(201).json({ wallpaper });
  } catch (error) {
    console.error('Wallpaper upload error:', error.message);
    res.status(500).json({ error: error.message || 'Wallpaper upload failed' });
  }
});

/**
 * PUT /api/wallpapers/:id
 * Edit metadata (title, category, team, isFeatured, isPublished)
 */
router.put('/:id', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid wallpaper ID format' });
    }

    const item = await Wallpaper.findById(req.params.id);
    if (!item) return res.status(404).json({ error: 'Wallpaper not found' });

    if (req.body.title !== undefined) {
      const t = String(req.body.title).trim();
      if (!t || t.length > 100) {
        return res.status(400).json({ error: 'Title is required (max 100 chars)' });
      }
      item.title = t;
    }
    if (req.body.category !== undefined) {
      if (!WALLPAPER_CATEGORIES.includes(req.body.category)) {
        return res.status(400).json({ error: 'Invalid category' });
      }
      item.category = req.body.category;
    }
    if (req.body.deviceType !== undefined) {
      const dt = String(req.body.deviceType).trim().toLowerCase();
      if (dt !== 'mobile' && dt !== 'pc') {
        return res.status(400).json({ error: 'deviceType must be "mobile" or "pc"' });
      }
      item.deviceType = dt;
    }
    if (req.body.team !== undefined) {
      item.team = String(req.body.team).trim().slice(0, 60);
    }
    if (req.body.isFeatured !== undefined) {
      item.isFeatured = Boolean(req.body.isFeatured);
    }
    if (req.body.isPublished !== undefined) {
      item.isPublished = Boolean(req.body.isPublished);
    }

    await item.save();
    res.json({ wallpaper: item });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

/**
 * DELETE /api/wallpapers/:id
 * Deletes wallpaper from both Cloudinary and MongoDB
 */
router.delete('/:id', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid wallpaper ID format' });
    }

    const wallpaper = await Wallpaper.findById(req.params.id);
    if (!wallpaper) return res.status(404).json({ error: 'Wallpaper not found' });

    if (wallpaper.imagePublicId) {
      await deleteFromCloudinary(wallpaper.imagePublicId);
    }
    await Wallpaper.findByIdAndDelete(req.params.id);

    res.json({ ok: true, message: 'Wallpaper deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete wallpaper' });
  }
});

module.exports = router;
