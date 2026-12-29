import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/wallpaper_model.dart';
import '../../providers/wallpaper_provider.dart';
import '../../widgets/common/stitch_primitives.dart';

class WallpaperPreviewScreen extends ConsumerStatefulWidget {
  final WallpaperModel wallpaper;

  const WallpaperPreviewScreen({super.key, required this.wallpaper});

  @override
  ConsumerState<WallpaperPreviewScreen> createState() =>
      _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState
    extends ConsumerState<WallpaperPreviewScreen> {
  final TransformationController _transformController =
      TransformationController();
  bool _showChrome = true;
  bool _downloading = false;
  bool _saved = false;
  double _progress = 0;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final zoomed = _transformController.value.getMaxScaleOnAxis() > 1.2;
    _transformController.value = zoomed
        ? Matrix4.identity()
        : Matrix4.diagonal3Values(2.2, 2.2, 1.0);
  }

  Future<void> _downloadToGallery() async {
    if (_downloading) return;
    HapticFeedback.mediumImpact();

    setState(() {
      _downloading = true;
      _progress = 0;
    });

    File? tempFile;
    try {
      // Request gallery permission (Android 10+ handles MediaStore without prompt)
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          throw Exception('Gallery permission denied. Please allow photo access.');
        }
      }

      final tempDir = await getTemporaryDirectory();
      final ext = widget.wallpaper.format.toLowerCase() == 'png' ? 'png' : 'jpg';
      final safeName = widget.wallpaper.title
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')
          .toLowerCase();
      final filePath =
          '${tempDir.path}/boxbox_${safeName}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      tempFile = File(filePath);

      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
      ));

      await dio.download(
        widget.wallpaper.imageUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() => _progress = received / total);
          }
        },
      );

      await Gal.putImage(filePath, album: 'BOX BOX');

      // Record download count (best-effort)
      ref.read(wallpapersProvider.notifier).recordDownload(widget.wallpaper.id);

      if (!mounted) return;
      setState(() {
        _downloading = false;
        _saved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.backgroundCard,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: AppColors.tealAccent, width: 1.5),
          ),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.tealAccent, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'SAVED TO GALLERY (ALBUM: BOX BOX)',
                  style: AppTypography.monoSmall.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    } on MissingPluginException {
      _showError(
        'Gallery saver plugin not registered in this build. Please stop and fully rebuild/reinstall the app (not Hot Reload).',
      );
    } on GalException catch (e) {
      _showError('Could not save wallpaper: ${e.type.message}');
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (tempFile != null && await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      if (mounted && _downloading) {
        setState(() => _downloading = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _downloading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.f1Red,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wallpaper;
    final fit = w.isPc ? BoxFit.contain : BoxFit.cover;
    final metaParts = <String>[
      w.isPc ? 'PC' : 'MOBILE',
      if (w.team.isNotEmpty) w.team.toUpperCase(),
      w.category.toUpperCase(),
      if (w.width > 0 && w.height > 0) '${w.width}×${w.height}',
      if (w.formattedSize.isNotEmpty) w.formattedSize,
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full-screen zoomable high-res wallpaper
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => _showChrome = !_showChrome),
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                transformationController: _transformController,
                minScale: 1.0,
                maxScale: 4.0,
                child: CachedNetworkImage(
                  imageUrl: w.imageUrl,
                  cacheManager: BoxBoxImageCache.mediaCache,
                  fit: fit,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, __) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: w.thumbnailUrl,
                        cacheManager: BoxBoxImageCache.mediaCache,
                        fit: fit,
                        errorWidget: (_, __, ___) => const SizedBox.shrink(),
                      ),
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.f1Red,
                          strokeWidth: 2,
                        ),
                      ),
                    ],
                  ),
                  errorWidget: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textTertiary,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top bar
          if (_showChrome)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  14,
                  MediaQuery.of(context).padding.top + 10,
                  14,
                  14,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    StitchIconButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onTap: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    StitchBadge(
                      label: w.isPc ? 'PC' : 'MOBILE',
                      borderColor: AppColors.borderHighlight,
                      textColor: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    StitchBadge(
                      label: w.resolutionLabel,
                      borderColor: w.resolutionLabel == '4K'
                          ? AppColors.racingGold
                          : AppColors.tealAccent,
                      textColor: w.resolutionLabel == '4K'
                          ? AppColors.racingGold
                          : AppColors.tealAccent,
                    ),
                  ],
                ),
              ),
            ),

          // Bottom metadata + download bar
          if (_showChrome)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  28,
                  16,
                  MediaQuery.of(context).padding.bottom + 18,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.94),
                      Colors.black.withValues(alpha: 0.65),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      w.title.toUpperCase(),
                      style: AppTypography.displayMedium.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metaParts.join(' • '),
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _downloading ? null : _downloadToGallery,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _saved ? AppColors.tealAccent : AppColors.f1Red,
                          foregroundColor:
                              _saved ? Colors.black : Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        icon: _downloading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _saved ? Icons.check : Icons.download_rounded,
                                size: 20,
                              ),
                        label: Text(
                          _downloading
                              ? (_progress > 0
                                  ? 'DOWNLOADING ${(_progress * 100).round()}%...'
                                  : 'DOWNLOADING...')
                              : _saved
                                  ? 'SAVED — DOWNLOAD AGAIN'
                                  : 'DOWNLOAD TO GALLERY',
                          style: AppTypography.labelLarge.copyWith(
                            color: _saved ? Colors.black : Colors.white,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'TAP IMAGE TO PREVIEW FULLSCREEN • DOUBLE-TAP TO ZOOM',
                      textAlign: TextAlign.center,
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
