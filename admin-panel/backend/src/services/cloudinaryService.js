const cloudinary = require('cloudinary').v2;

// Configure Cloudinary
cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET,
  secure: true,
});

/**
 * Upload a file buffer to Cloudinary
 * @param {Buffer} buffer - File buffer
 * @param {string} folder - Cloudinary folder name
 * @returns {Promise<{url: string, publicId: string}>}
 */
const uploadToCloudinary = (buffer, folder = 'boxbox') => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder,
        resource_type: 'image',
        transformation: [
          { width: 1200, crop: 'limit', quality: 'auto:good', fetch_format: 'auto' },
        ],
      },
      (error, result) => {
        if (error) return reject(error);
        resolve({
          url: result.secure_url,
          publicId: result.public_id,
          width: result.width,
          height: result.height,
        });
      }
    );
    uploadStream.end(buffer);
  });
};

/**
 * Upload a high-resolution wallpaper buffer without downscaling the original.
 * Also returns a fast transformed WebP thumbnail URL for grid display.
 * @param {Buffer} buffer - File buffer
 * @param {string} folder - Cloudinary folder name
 * @returns {Promise<{url: string, thumbnailUrl: string, publicId: string, width: number, height: number, format: string, bytes: number}>}
 */
const uploadWallpaperToCloudinary = (buffer, folder = 'boxbox/wallpapers') => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder,
        resource_type: 'image',
        // Preserve original full resolution — never downscale wallpapers
      },
      (error, result) => {
        if (error) return reject(error);
        const thumbnailUrl = cloudinary.url(result.public_id, {
          secure: true,
          transformation: [
            { width: 520, crop: 'limit', quality: 'auto', fetch_format: 'auto' },
          ],
        });
        resolve({
          url: result.secure_url,
          thumbnailUrl,
          publicId: result.public_id,
          width: result.width,
          height: result.height,
          format: result.format,
          bytes: result.bytes,
        });
      }
    );
    uploadStream.end(buffer);
  });
};

/**
 * Delete an image from Cloudinary by public_id
 * @param {string} publicId
 */
const deleteFromCloudinary = async (publicId) => {
  if (!publicId) return;
  try {
    await cloudinary.uploader.destroy(publicId);
    console.log(`🗑️  Deleted from Cloudinary: ${publicId}`);
  } catch (error) {
    console.error('Cloudinary delete error:', error.message);
  }
};

module.exports = {
  uploadToCloudinary,
  uploadWallpaperToCloudinary,
  deleteFromCloudinary,
  cloudinary,
};
