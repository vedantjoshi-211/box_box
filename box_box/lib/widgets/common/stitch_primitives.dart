import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/f1_circuit_paths.dart';

/// Tiny 5-dot F1 starting lights indicator for the app header
class StartingLightsRow extends StatelessWidget {
  final int litCount;
  final double dotSize;

  const StartingLightsRow({
    super.key,
    this.litCount = 3,
    this.dotSize = 7,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final isLit = i < litCount;
        return Padding(
          padding: EdgeInsets.only(right: i == 4 ? 0 : 4),
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isLit ? AppColors.f1Red : AppColors.backgroundElevated,
              border: Border.all(
                color: isLit ? AppColors.f1Red : AppColors.border,
                width: 1,
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Crisp 4x4 checkered flag square motif (from Stitch header strip)
class CheckeredSquare extends StatelessWidget {
  final double size;

  const CheckeredSquare({super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: CustomPaint(
        painter: _CheckeredPainter(),
      ),
    );
  }
}

class _CheckeredPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / 4;
    final cellH = size.height / 4;
    final lightPaint = Paint()..color = AppColors.textPrimary;
    final darkPaint = Paint()..color = AppColors.backgroundPrimary;

    for (int r = 0; r < 4; r++) {
      for (int c = 0; c < 4; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH),
          (r + c) % 2 == 0 ? lightPaint : darkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sharp 0px section header with Bebas Neue title + yellow action link
class StitchSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const StitchSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.headlineMedium.copyWith(fontSize: 22),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 2, left: 8),
              child: Text(
                actionLabel!.toUpperCase(),
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.racingGold,
                  fontSize: 10.5,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Sharp 0px telemetry status / numeric badge
class StitchBadge extends StatelessWidget {
  final String label;
  final Color borderColor;
  final Color textColor;
  final Color backgroundColor;
  final Color? dotColor;

  const StitchBadge({
    super.key,
    required this.label,
    this.borderColor = AppColors.border,
    this.textColor = AppColors.textPrimary,
    this.backgroundColor = AppColors.backgroundPrimary,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label.toUpperCase(),
            style: AppTypography.monoSmall.copyWith(
              color: textColor,
              fontSize: 10,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders the REAL Formula 1 circuit layout from normalized GeoJSON track data
/// (`bacinger/f1-circuits`, aspect-corrected with north pointing up).
/// Falls back cleanly to a stylized outline if a circuit key is unrecognized.
class CircuitVectorMark extends StatelessWidget {
  final String seed;
  final double width;
  final double height;
  final Color strokeColor;

  const CircuitVectorMark({
    super.key,
    required this.seed,
    this.width = 96,
    this.height = 60,
    this.strokeColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final pts = resolveRealCircuitPoints(seed);
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CircuitPainter(
          points: pts,
          strokeColor: strokeColor,
        ),
      ),
    );
  }
}

/// Resolves real F1 circuit coordinates by matching circuit short name,
/// location, meeting name, or country name.
List<List<double>>? resolveRealCircuitPoints(String raw) {
  final s = raw.toLowerCase();
  const matchers = <String, List<String>>{
    'melbourne': ['melbourne', 'albert park', 'australia'],
    'shanghai': ['shanghai', 'china', 'chinese'],
    'suzuka': ['suzuka', 'japan', 'japanese'],
    'sakhir': ['sakhir', 'bahrain'],
    'jeddah': ['jeddah', 'saudi'],
    'miami': ['miami'],
    'imola': ['imola', 'emilia'],
    'monaco': ['monaco', 'monte carlo'],
    'barcelona': ['barcelona', 'catalunya', 'montmel'],
    'madrid': ['madrid', 'madring'],
    'montreal': ['montreal', 'montréal', 'gilles', 'canada', 'canadian'],
    'portimao': ['portimao', 'portimão', 'algarve', 'portugal', 'portuguese'],
    'spielberg': ['spielberg', 'red bull ring', 'austria', 'austrian'],
    'silverstone': ['silverstone', 'brit', 'great britain', 'uk'],
    'spa': ['spa', 'francorchamps', 'belgi'],
    'budapest': ['budapest', 'hungar', 'mogyor'],
    'zandvoort': ['zandvoort', 'dutch', 'netherland'],
    'monza': ['monza', 'italian', 'italy'],
    'baku': ['baku', 'azerbaijan'],
    'istanbul': ['istanbul', 'turk'],
    'singapore': ['singapore', 'marina bay'],
    'austin': ['austin', 'americas', 'cota', 'united states'],
    'mexico': ['mexico', 'hermanos'],
    'interlagos': ['interlagos', 'sao paulo', 'são paulo', 'brazil', 'paulo'],
    'las_vegas': ['vegas'],
    'lusail': ['lusail', 'losail', 'qatar'],
    'yas_marina': ['yas marina', 'abu dhabi'],
  };

  for (final entry in matchers.entries) {
    if (entry.value.any((token) => s.contains(token))) {
      return kF1CircuitPaths[entry.key];
    }
  }
  if (s.contains('spanish') || s.contains('spain')) {
    return kF1CircuitPaths['barcelona'];
  }
  return null;
}

class _CircuitPainter extends CustomPainter {
  final List<List<double>>? points;
  final Color strokeColor;

  _CircuitPainter({
    required this.points,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pts = points;
    if (pts == null || pts.length < 3) {
      // Minimal fallback loop if an unknown circuit appears
      final r = Rect.fromLTWH(size.width * 0.12, size.height * 0.2, size.width * 0.76, size.height * 0.6);
      canvas.drawRect(
        r,
        Paint()
          ..color = strokeColor.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      return;
    }

    // Fit square normalized track inside canvas while preserving aspect ratio
    final pad = 5.0;
    final drawW = math.max(1.0, size.width - pad * 2);
    final drawH = math.max(1.0, size.height - pad * 2);
    final scale = math.min(drawW, drawH);

    // Center the actual bounding box of points
    double minX = 1.0, maxX = 0.0, minY = 1.0, maxY = 0.0;
    for (final p in pts) {
      if (p[0] < minX) minX = p[0];
      if (p[0] > maxX) maxX = p[0];
      if (p[1] < minY) minY = p[1];
      if (p[1] > maxY) maxY = p[1];
    }
    final contentW = math.max(0.01, maxX - minX);
    final contentH = math.max(0.01, maxY - minY);
    final fitScale = math.min(drawW / contentW, drawH / contentH);
    final tx = (size.width - contentW * fitScale) / 2.0 - minX * fitScale;
    final ty = (size.height - contentH * fitScale) / 2.0 - minY * fitScale;

    final path = Path();
    for (int i = 0; i < pts.length; i++) {
      final x = pts[i][0] * fitScale + tx;
      final y = pts[i][1] * fitScale + ty;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Soft outer glow halo for crisp readability on dark cards
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Main real circuit tarmac outline
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, scale * 0.036)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Start / Finish marker dot (racing red)
    final startX = pts[0][0] * fitScale + tx;
    final startY = pts[0][1] * fitScale + ty;
    canvas.drawCircle(
      Offset(startX, startY),
      3.3,
      Paint()..color = AppColors.f1Red,
    );
    canvas.drawCircle(
      Offset(startX, startY),
      1.3,
      Paint()..color = Colors.white,
    );

    // Sector marker dot (warm yellow)
    final mid = pts[(pts.length * 0.45).floor()];
    canvas.drawCircle(
      Offset(mid[0] * fitScale + tx, mid[1] * fitScale + ty),
      2.3,
      Paint()..color = AppColors.racingGold,
    );
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter old) =>
      old.points != points || old.strokeColor != strokeColor;
}

/// Square bordered header action button (bell / refresh / back)
class StitchIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final int badgeCount;

  const StitchIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: 20),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                color: AppColors.f1Red,
                constraints: const BoxConstraints(minWidth: 18, minHeight: 16),
                child: Text(
                  badgeCount > 9 ? '9+' : '$badgeCount',
                  textAlign: TextAlign.center,
                  style: AppTypography.monoSmall.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Returns a consistent F1 constructor accent color from constructor ID/name.
Color getF1TeamColor(String idOrName) {
  final s = idOrName.toLowerCase();
  if (s.contains('red_bull') || s.contains('red bull')) return AppColors.redBull;
  if (s.contains('mclaren')) return AppColors.mclaren;
  if (s.contains('ferrari')) return AppColors.ferrari;
  if (s.contains('mercedes')) return AppColors.mercedes;
  if (s.contains('aston')) return AppColors.astonMartin;
  if (s.contains('alpine')) return AppColors.alpine;
  if (s.contains('haas')) return AppColors.haas;
  if (s.contains('williams')) return AppColors.williams;
  if (s.contains('audi')) return const Color(0xFFBB0A30);
  if (s.contains('cadillac')) return const Color(0xFF8C96A6);
  if (s.contains('sauber') || s.contains('kick')) {
    return AppColors.kickSauber;
  }
  if (s.contains('rb') || s.contains('racing bulls') || s.contains('alphatauri')) {
    return AppColors.racingBulls;
  }
  return AppColors.f1Red;
}

/// Maps common F1 country codes to emoji flags
String countryFlagEmoji(String code) {
  const map = {
    'BRN': '🇧🇭', 'BHR': '🇧🇭',
    'SAU': '🇸🇦', 'KSA': '🇸🇦',
    'AUS': '🇦🇺',
    'JPN': '🇯🇵',
    'CHN': '🇨🇳',
    'USA': '🇺🇸',
    'ITA': '🇮🇹',
    'MON': '🇲🇨', 'MCO': '🇲🇨',
    'CAN': '🇨🇦',
    'ESP': '🇪🇸',
    'AUT': '🇦🇹',
    'GBR': '🇬🇧',
    'HUN': '🇭🇺',
    'BEL': '🇧🇪',
    'NLD': '🇳🇱', 'NED': '🇳🇱',
    'AZE': '🇦🇿',
    'SGP': '🇸🇬',
    'MEX': '🇲🇽',
    'BRA': '🇧🇷',
    'QAT': '🇶🇦',
    'UAE': '🇦🇪', 'ARE': '🇦🇪',
  };
  return map[code.toUpperCase()] ?? '🏁';
}

/// Safe helper to format a double points delta
String formatPointsGap(double leaderPts, double pts) {
  final diff = leaderPts - pts;
  if (diff <= 0) return 'LDR';
  return '-${diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1)}';
}

/// Safe parse double for standings points
double parsePts(String raw) => double.tryParse(raw) ?? 0.0;

/// Format duration nicely for countdown
String pad2(int n) => math.max(0, n).toString().padLeft(2, '0');
