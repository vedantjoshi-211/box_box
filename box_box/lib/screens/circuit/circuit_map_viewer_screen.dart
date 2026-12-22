import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/stitch_primitives.dart';

/// Full-screen infinite-resolution zoomable F1 circuit map viewer.
///
/// Renders exact real aspect-corrected GeoJSON track coordinates via
/// [CustomPainter] inside an [InteractiveViewer] (1.0x → 6.5x pinch zoom,
/// smooth pan, double-tap toggle zoom) so the map stays razor-sharp at
/// every zoom level with zero pixelation or blur.
class CircuitMapViewerScreen extends StatefulWidget {
  final String seed;
  final String title;
  final String subtitle;
  final String? badgeLabel;
  final String? dateLabel;
  final String? countryCode;

  const CircuitMapViewerScreen({
    super.key,
    required this.seed,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    this.dateLabel,
    this.countryCode,
  });

  /// Helper to open the full-screen viewer with a crisp fade transition.
  static Future<void> open(
    BuildContext context, {
    required String seed,
    required String title,
    required String subtitle,
    String? badgeLabel,
    String? dateLabel,
    String? countryCode,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => CircuitMapViewerScreen(
          seed: seed,
          title: title,
          subtitle: subtitle,
          badgeLabel: badgeLabel,
          dateLabel: dateLabel,
          countryCode: countryCode,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  State<CircuitMapViewerScreen> createState() => _CircuitMapViewerScreenState();
}

class _CircuitMapViewerScreenState extends State<CircuitMapViewerScreen>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _zoomAnimController;
  Animation<Matrix4>? _zoomAnimation;
  double _currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(() {
        if (_zoomAnimation != null) {
          _transformController.value = _zoomAnimation!.value;
        }
      });

    _transformController.addListener(() {
      final scale = _transformController.value.getMaxScaleOnAxis();
      if ((scale - _currentScale).abs() > 0.02) {
        setState(() => _currentScale = scale);
      }
    });
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    _zoomAnimation = Matrix4Tween(
      begin: _transformController.value,
      end: target,
    ).animate(CurvedAnimation(
      parent: _zoomAnimController,
      curve: Curves.easeOutCubic,
    ));
    _zoomAnimController.forward(from: 0);
  }

  void _resetZoom() {
    _animateTo(Matrix4.identity());
  }

  void _handleDoubleTap(TapDownDetails details, Size viewportSize) {
    if (_currentScale > 1.35) {
      _resetZoom();
      return;
    }
    const targetScale = 2.8;
    final pos = details.localPosition;
    final dx = viewportSize.width / 2 - pos.dx * targetScale;
    final dy = viewportSize.height / 2 - pos.dy * targetScale;
    final matrix = Matrix4.identity()
      ..setEntry(0, 3, dx)
      ..setEntry(1, 3, dy)
      ..setEntry(0, 0, targetScale)
      ..setEntry(1, 1, targetScale);
    _animateTo(matrix);
  }

  @override
  Widget build(BuildContext context) {
    final pts = resolveRealCircuitPoints(widget.seed);

    return Scaffold(
      backgroundColor: const Color(0xFF070709),
      body: SafeArea(
        child: Column(
          children: [
            // Header bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (widget.badgeLabel != null) ...[
                              StitchBadge(
                                label: widget.badgeLabel!,
                                borderColor: AppColors.f1Red,
                                dotColor: AppColors.f1Red,
                                textColor: Colors.white,
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (widget.dateLabel != null)
                              Flexible(
                                child: Text(
                                  '${widget.countryCode != null ? '${countryFlagEmoji(widget.countryCode!)} ' : ''}${widget.dateLabel!.toUpperCase()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.monoSmall.copyWith(
                                    color: AppColors.racingGold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.title.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headlineMedium.copyWith(
                            color: Colors.white,
                            fontSize: 26,
                          ),
                        ),
                        Text(
                          widget.subtitle.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.monoSmall.copyWith(
                            color: const Color(0xFFD0CEC9),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StitchIconButton(
                    icon: Icons.close,
                    tooltip: 'Close',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Interactive zoomable infinite-resolution track canvas
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewport = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );

                  return Stack(
                    children: [
                      // Subtle engineering telemetry blueprint grid
                      const Positioned.fill(
                        child: CustomPaint(painter: _BlueprintGridPainter()),
                      ),

                      // Pinch/pan/double-tap high-precision vector circuit map
                      GestureDetector(
                        onDoubleTapDown: (d) => _handleDoubleTap(d, viewport),
                        child: InteractiveViewer(
                          transformationController: _transformController,
                          minScale: 1.0,
                          maxScale: 6.5,
                          boundaryMargin: const EdgeInsets.all(140),
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox(
                            width: viewport.width,
                            height: viewport.height,
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: CustomPaint(
                                painter: _HighResCircuitPainter(points: pts),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Top-right live zoom readout
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.86),
                            border: Border.all(color: AppColors.border, width: 1),
                          ),
                          child: Text(
                            '${_currentScale.toStringAsFixed(1)}×',
                            style: AppTypography.monoSmall.copyWith(
                              color: _currentScale > 1.05
                                  ? AppColors.racingGold
                                  : Colors.white,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ),

                      // North compass marker
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.86),
                            border: Border.all(color: AppColors.border, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.north,
                                color: AppColors.f1Red,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'N',
                                style: AppTypography.monoSmall.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Bottom telemetry legend & zoom controls
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 2),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _legendDot(AppColors.f1Red, 'S1'),
                          const SizedBox(width: 12),
                          _legendDot(const Color(0xFF00D2BE), 'S2'),
                          const SizedBox(width: 12),
                          _legendDot(AppColors.racingGold, 'S3'),
                          const SizedBox(width: 12),
                          _legendDot(Colors.white, 'S/F'),
                        ],
                      ),
                      if (_currentScale > 1.05)
                        GestureDetector(
                          onTap: _resetZoom,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.f1Red,
                              border: Border.all(color: AppColors.f1Red),
                            ),
                            child: Text(
                              'RESET ZOOM',
                              style: AppTypography.monoSmall.copyWith(
                                color: Colors.white,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                        )
                      else
                        Text(
                          'PINCH / DOUBLE-TAP TO ZOOM',
                          style: AppTypography.monoSmall.copyWith(
                            color: const Color(0xFFB8B6B1),
                            fontSize: 9.5,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 4, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.monoSmall.copyWith(
            color: Colors.white,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _BlueprintGridPainter extends CustomPainter {
  const _BlueprintGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = const Color(0xFF15151A)
      ..strokeWidth = 0.8;
    final majorPaint = Paint()
      ..color = const Color(0xFF1E1E26)
      ..strokeWidth = 1.0;

    const step = 28.0;
    for (double x = 0, i = 0; x <= size.width; x += step, i++) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i % 4 == 0 ? majorPaint : minorPaint,
      );
    }
    for (double y = 0, i = 0; y <= size.height; y += step, i++) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % 4 == 0 ? majorPaint : minorPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// High-resolution vector track painter with 3-sector official F1 coloring,
/// start/finish marker, sector split dots, and direction chevron.
class _HighResCircuitPainter extends CustomPainter {
  final List<List<double>>? points;

  _HighResCircuitPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final pts = points;
    if (pts == null || pts.length < 4) return;

    double minX = 1.0, maxX = 0.0, minY = 1.0, maxY = 0.0;
    for (final p in pts) {
      if (p[0] < minX) minX = p[0];
      if (p[0] > maxX) maxX = p[0];
      if (p[1] < minY) minY = p[1];
      if (p[1] > maxY) maxY = p[1];
    }
    final contentW = math.max(0.01, maxX - minX);
    final contentH = math.max(0.01, maxY - minY);
    final fitScale = math.min(size.width / contentW, size.height / contentH);
    final tx = (size.width - contentW * fitScale) / 2.0 - minX * fitScale;
    final ty = (size.height - contentH * fitScale) / 2.0 - minY * fitScale;

    Offset toPx(List<double> p) => Offset(p[0] * fitScale + tx, p[1] * fitScale + ty);

    final fullPath = Path();
    final pxPts = pts.map(toPx).toList();
    fullPath.moveTo(pxPts[0].dx, pxPts[0].dy);
    for (int i = 1; i < pxPts.length; i++) {
      fullPath.lineTo(pxPts[i].dx, pxPts[i].dy);
    }
    fullPath.close();

    // 1. Wide outer asphalt casing
    canvas.drawPath(
      fullPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // 2. Dark tarmac roadbed
    canvas.drawPath(
      fullPath,
      Paint()
        ..color = const Color(0xFF1F1F26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // 3. Official-style 3-sector racing line colors
    final metrics = fullPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final m = metrics.first;
    final len = m.length;

    final sectors = [
      (0.0, len / 3.0, AppColors.f1Red),
      (len / 3.0, 2.0 * len / 3.0, const Color(0xFF00D2BE)),
      (2.0 * len / 3.0, len, AppColors.racingGold),
    ];

    for (final (start, end, color) in sectors) {
      final seg = m.extractPath(start, end);
      canvas.drawPath(
        seg,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.butt,
      );
    }

    // 4. Sector split marker labels (S1 / S2 / S3)
    void drawLabel(double dist, String text, Color bgColor, Color fgColor) {
      final t = m.getTangentForOffset(dist);
      if (t == null) return;
      final normal = Offset(-t.vector.dy, t.vector.dx);
      final pos = t.position + normal * 18.0;

      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: fgColor,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final rect = Rect.fromCenter(
        center: pos,
        width: tp.width + 8,
        height: tp.height + 4,
      );
      canvas.drawRect(rect, Paint()..color = bgColor);
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    drawLabel(len * 0.16, 'S1', AppColors.f1Red, Colors.white);
    drawLabel(len * 0.50, 'S2', const Color(0xFF00D2BE), Colors.black);
    drawLabel(len * 0.83, 'S3', AppColors.racingGold, Colors.black);

    // 5. Sector split dots
    for (final d in [len / 3.0, 2.0 * len / 3.0]) {
      final p = m.getTangentForOffset(d)?.position;
      if (p != null) {
        canvas.drawCircle(p, 4.5, Paint()..color = Colors.black);
        canvas.drawCircle(p, 2.8, Paint()..color = Colors.white);
      }
    }

    // 6. Start / Finish perpendicular checkered line & label
    final sf = m.getTangentForOffset(0);
    if (sf != null) {
      final n = Offset(-sf.vector.dy, sf.vector.dx);
      canvas.drawLine(
        sf.position - n * 9,
        sf.position + n * 9,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 3.5,
      );
      canvas.drawCircle(
        sf.position,
        4.2,
        Paint()..color = AppColors.f1Red,
      );
      canvas.drawCircle(
        sf.position,
        1.8,
        Paint()..color = Colors.white,
      );
      drawLabel(0, 'S/F', Colors.white, Colors.black);
    }

    // 7. Direction chevron near S1 start
    final dir = m.getTangentForOffset(len * 0.06);
    if (dir != null) {
      final angle = math.atan2(dir.vector.dy, dir.vector.dx);
      canvas.save();
      canvas.translate(dir.position.dx, dir.position.dy);
      canvas.rotate(angle);
      final arrow = Path()
        ..moveTo(6, 0)
        ..lineTo(-4, -4.5)
        ..lineTo(-2, 0)
        ..lineTo(-4, 4.5)
        ..close();
      canvas.drawPath(arrow, Paint()..color = Colors.white);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _HighResCircuitPainter old) =>
      old.points != points;
}
