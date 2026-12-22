import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../../services/ad_service.dart';

/// BOX BOX — Aggressive F1-themed Splash Screen
///
/// Visual palette inspired by the dark matte charcoal + racing red-orange
/// brand identity: `#0D0D0F` carbon background, `#FFFFFF` stacked BOX BOX
/// wheel-rim emblem, `#FF2A14` / `#E10600` soft-compound accents & gantry.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Brand palette (matches the new splash artwork)
  static const Color _bgTop = Color(0xFF0A0A0C);
  static const Color _bgMid = Color(0xFF141416);
  static const Color _bgBottom = Color(0xFF0B0B0D);
  static const Color _raceRed = Color(0xFFFF3119);
  static const Color _f1RedDeep = Color(0xFFE10600);
  static const Color _trackLine = Color(0xFF28282C);

  // Master timeline controllers
  late final AnimationController _introController; // Circuit trace + streaks
  late final AnimationController _slamController; // Aggressive logo slam
  late final AnimationController _wheelController; // High-RPM wheel spin
  late final AnimationController _shakeController; // Impact camera shake
  late final AnimationController _flashController; // Impact flash & shockwave
  late final AnimationController _lightsOutController; // Lights-out burst
  late final AnimationController _streakLoopController; // Continuous speed lines
  late final AnimationController _exitController; // Zoom-out launch transition

  // 5 F1 gantry lights
  static const int _numLights = 5;
  final List<AnimationController> _lightControllers = [];
  final List<bool> _lightsOn = List.filled(_numLights, false);
  bool _lightsOut = false;
  bool _showTagline = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: _bgBottom,
      systemNavigationBarIconBrightness: Brightness.light,
    ));

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _slamController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _lightsOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );

    _streakLoopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    for (int i = 0; i < _numLights; i++) {
      _lightControllers.add(
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 180),
        ),
      );
    }

    // Pre-load startup interstitial ad
    AdService.instance.loadInterstitialAd(
      onAdLoaded: () => debugPrint('Startup ad loaded'),
      onAdFailedToLoad: () => debugPrint('Startup ad failed to load'),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    // Phase 1: Track curve trace + streaks ignite
    _introController.forward();
    await Future.delayed(const Duration(milliseconds: 160));
    if (!mounted) return;

    // Phase 2: Aggressive BOX / BOX slam + high-RPM tire spin
    _slamController.forward();
    _wheelController.forward();

    // Trigger camera shake + shockwave flash at slam impact
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _shakeController.forward(from: 0);
    _flashController.forward(from: 0);
    HapticFeedback.heavyImpact();

    // Phase 3: Rapid 5-light F1 start sequence
    await Future.delayed(const Duration(milliseconds: 460));
    for (int i = 0; i < _numLights; i++) {
      if (!mounted) return;
      setState(() => _lightsOn[i] = true);
      _lightControllers[i].forward();
      HapticFeedback.selectionClick();
      await Future.delayed(const Duration(milliseconds: 240));
    }

    // Brief tense hold (all 5 lights burning)
    await Future.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;

    // Phase 4: LIGHTS OUT — dramatic simultaneous snap + burst
    setState(() {
      _lightsOut = true;
      _showTagline = true;
    });
    for (final ctrl in _lightControllers) {
      ctrl.reverse();
    }
    _lightsOutController.forward(from: 0);
    _shakeController.forward(from: 0);
    HapticFeedback.mediumImpact();

    // Hold tagline briefly so user absorbs the punch
    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;

    // Phase 5: Aggressive zoom-through launch exit
    await _exitController.forward();
    if (!mounted) return;

    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    if (_navigated) return;
    _navigated = true;

    Widget destination = const LoginScreen();
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;
        if (refreshedUser != null) {
          destination = const HomeScreen();
        } else {
          await AuthService.signOut();
        }
      } catch (e) {
        debugPrint('⚠️ User reload failed (account deleted/invalid): $e');
        await AuthService.signOut();
        destination = const LoginScreen();
      }
    }

    if (!mounted) return;

    // Consume pending notification deep-link (cold start tap)
    final pendingData = NotificationService.pendingInitialRoute;
    if (pendingData != null && destination is HomeScreen) {
      NotificationService.pendingInitialRoute = null;
      debugPrint('📥 Splash consuming pending notification route: $pendingData');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionDuration: const Duration(milliseconds: 380),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 350));
        NotificationService.instance.handlePendingPayload(pendingData);
      });
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => destination,
        transitionDuration: const Duration(milliseconds: 380),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    _slamController.dispose();
    _wheelController.dispose();
    _shakeController.dispose();
    _flashController.dispose();
    _lightsOutController.dispose();
    _streakLoopController.dispose();
    _exitController.dispose();
    for (final ctrl in _lightControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Calculates decaying high-frequency screen shake on impact
  Offset _computeShakeOffset() {
    final t = _shakeController.value;
    if (t <= 0 || t >= 1) return Offset.zero;
    final damping = (1 - t) * (1 - t);
    final dx = math.sin(t * math.pi * 12) * 10.0 * damping;
    final dy = math.cos(t * math.pi * 9) * 5.0 * damping;
    return Offset(dx, dy);
  }

  @override
  Widget build(BuildContext context) {
    final merged = Listenable.merge([
      _introController,
      _slamController,
      _wheelController,
      _shakeController,
      _flashController,
      _lightsOutController,
      _streakLoopController,
      _exitController,
    ]);

    return Scaffold(
      backgroundColor: _bgBottom,
      body: AnimatedBuilder(
        animation: merged,
        builder: (context, _) {
          final shake = _computeShakeOffset();
          final exitT = Curves.easeInCubic.transform(_exitController.value);
          final exitScale = 1.0 + (exitT * 0.28);
          final exitOpacity = (1.0 - exitT).clamp(0.0, 1.0);

          return Opacity(
            opacity: exitOpacity,
            child: Transform.translate(
              offset: shake,
              child: Transform.scale(
                scale: exitScale,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Matte dark charcoal gradient background
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_bgTop, _bgMid, _bgBottom],
                          stops: [0.0, 0.48, 1.0],
                        ),
                      ),
                    ),

                    // 2. Subtle pulsing red-orange core radial glow
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.04),
                          radius: 0.72 + (_lightsOutController.value * 0.35),
                          colors: [
                            _raceRed.withValues(
                              alpha: (0.09 * _slamController.value) +
                                  (0.22 * (1 - _lightsOutController.value) *
                                      (_lightsOut ? 1 : 0)) +
                                  (0.14 * math.sin(_flashController.value * math.pi)),
                            ),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    // 3. Flowing F1 circuit curve outline (like reference image)
                    CustomPaint(
                      painter: _TrackOutlinePainter(
                        progress: Curves.easeOutCubic.transform(_introController.value),
                        pulse: _lightsOut ? (1 - _lightsOutController.value) : 0,
                        baseColor: _trackLine,
                        accentColor: _raceRed,
                      ),
                    ),

                    // 4. Aggressive diagonal speed streaks + carbon scanlines
                    CustomPaint(
                      painter: _SpeedStreaksPainter(
                        loopValue: _streakLoopController.value,
                        intensity: _lightsOut
                            ? (1.0 - _lightsOutController.value * 0.7)
                            : (0.35 + _slamController.value * 0.65),
                        raceRed: _raceRed,
                      ),
                    ),

                    // 5. Impact shockwave ring radiating from center logo
                    if (_flashController.value > 0 && _flashController.value < 1)
                      CustomPaint(
                        painter: _ShockwavePainter(
                          progress: Curves.easeOutQuart.transform(_flashController.value),
                          color: _raceRed,
                        ),
                      ),

                    // 6. Lights-out horizontal laser sweep
                    if (_lightsOut && _lightsOutController.value < 1)
                      CustomPaint(
                        painter: _LightsOutBurstPainter(
                          progress: Curves.easeOutCubic.transform(_lightsOutController.value),
                          color: _raceRed,
                        ),
                      ),

                    // 7. Foreground content
                    SafeArea(
                      child: Column(
                        children: [
                          // Top telemetry chip bar
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Opacity(
                                  opacity: _introController.value.clamp(0.0, 1.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: _lightsOut ? Colors.greenAccent : _raceRed,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: (_lightsOut ? Colors.greenAccent : _raceRed)
                                                  .withValues(alpha: 0.9),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _lightsOut ? 'SESSION LIVE' : 'PIT WALL INIT',
                                        style: GoogleFonts.orbitron(
                                          color: Colors.white.withValues(alpha: 0.55),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Opacity(
                                  opacity: _introController.value.clamp(0.0, 1.0),
                                  child: Text(
                                    'DRS • READY',
                                    style: GoogleFonts.orbitron(
                                      color: _raceRed.withValues(alpha: 0.85),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(flex: 5),

                          // Central aggressive stacked BOX / BOX wheel-rim logo
                          _buildAnimatedEmblem(),

                          const SizedBox(height: 44),

                          // Compact aggressive 5-light F1 start gantry
                          _buildStartGantry(),

                          const SizedBox(height: 18),

                          // Status label / LIGHTS OUT punch
                          SizedBox(
                            height: 24,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, anim) => ScaleTransition(
                                scale: Tween<double>(begin: 0.7, end: 1.0).animate(
                                  CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                                ),
                                child: FadeTransition(opacity: anim, child: child),
                              ),
                              child: _lightsOut
                                  ? Text(
                                      'LIGHTS OUT. AWAY WE GO.',
                                      key: const ValueKey('out'),
                                      style: GoogleFonts.orbitron(
                                        color: _raceRed,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 3.2,
                                        shadows: [
                                          Shadow(
                                            color: _raceRed.withValues(alpha: 0.8),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),
                                    )
                                  : Text(
                                      'HOLD FOR LIGHTS OUT',
                                      key: const ValueKey('hold'),
                                      style: GoogleFonts.titilliumWeb(
                                        color: Colors.white.withValues(alpha: 0.42),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 3.2,
                                      ),
                                    ),
                            ),
                          ),

                          const Spacer(flex: 4),

                          // Bottom tagline + reference red-orange dash + RPM rev strip
                          Padding(
                            padding: const EdgeInsets.fromLTRB(32, 0, 32, 26),
                            child: Column(
                              children: [
                                AnimatedOpacity(
                                  opacity: _showTagline ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 420),
                                  child: Text(
                                    '"everything before and after lights out"',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.titilliumWeb(
                                      color: Colors.white.withValues(alpha: 0.62),
                                      fontSize: 12.5,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Signature sharp bottom accent dash (from reference)
                                _buildRpmDash(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 8. Brief impact white/red strobe flash overlay
                    if (_flashController.value > 0 && _flashController.value < 0.35)
                      IgnorePointer(
                        child: Container(
                          color: Colors.white.withValues(
                            alpha: (1 - (_flashController.value / 0.35)) * 0.12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Stacked BOX / BOX emblem matching the reference artwork with
  /// aggressive left/right slam motion and spinning F1 wheel-rim O's.
  Widget _buildAnimatedEmblem() {
    final slamT = Curves.easeOutBack.transform(_slamController.value);
    final opacity = (_slamController.value * 2.2).clamp(0.0, 1.0);
    // Aggressive horizontal slide-in from opposite sides
    final topSlideX = (1.0 - slamT) * -220.0;
    final bottomSlideX = (1.0 - slamT) * 220.0;
    // Slight aggressive racing skew that snaps straight on impact
    final skew = (1.0 - Curves.easeOutCubic.transform(_slamController.value)) * -0.22;

    // Fast high-RPM spin decelerating smoothly to exact showcase angle
    final spinCurve = Curves.easeOutExpo.transform(_wheelController.value);
    final topWheelAngle = (1.0 - spinCurve) * (math.pi * 8) - 0.15;
    final bottomWheelAngle = -(1.0 - spinCurve) * (math.pi * 7) + 0.18;

    return Opacity(
      opacity: opacity,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(0, 1, skew)
          ..scale(0.86 + (slamT * 0.14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(topSlideX, 0),
              child: _buildBoxWordRow(
                wheelAngle: topWheelAngle,
                arcColor: _raceRed,
                arcStartAngle: -math.pi * 0.72,
                arcSweepAngle: math.pi * 1.15,
                glowArc: true,
              ),
            ),
            const SizedBox(height: 10),
            Transform.translate(
              offset: Offset(bottomSlideX, 0),
              child: _buildBoxWordRow(
                wheelAngle: bottomWheelAngle,
                arcColor: Colors.white,
                arcStartAngle: -math.pi * 0.45,
                arcSweepAngle: math.pi * 1.12,
                glowArc: _lightsOut,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoxWordRow({
    required double wheelAngle,
    required Color arcColor,
    required double arcStartAngle,
    required double arcSweepAngle,
    required bool glowArc,
  }) {
    final letterStyle = GoogleFonts.orbitron(
      color: Colors.white,
      fontSize: 64,
      fontWeight: FontWeight.w900,
      height: 0.92,
      letterSpacing: 1.5,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.7),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('B', style: letterStyle),
        const SizedBox(width: 6),
        SizedBox(
          width: 64,
          height: 64,
          child: CustomPaint(
            painter: _WheelRimPainter(
              angle: wheelAngle,
              arcColor: arcColor,
              arcStartAngle: arcStartAngle,
              arcSweepAngle: arcSweepAngle,
              glowArc: glowArc,
              hubColor: _raceRed,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text('X', style: letterStyle),
      ],
    );
  }

  /// Sharp carbon F1 5-light start gantry
  Widget _buildStartGantry() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0B0D).withValues(alpha: 0.9),
        borderRadius: BorderRadius.zero,
        border: Border.all(
          color: _lightsOut
              ? _raceRed.withValues(alpha: 0.45 * (1 - _lightsOutController.value))
              : Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_numLights, (i) {
          return AnimatedBuilder(
            animation: _lightControllers[i],
            builder: (_, __) {
              final v = _lightControllers[i].value;
              final active = _lightsOn[i] && !_lightsOut;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dual-bulb stacked F1 gantry pod look
                    for (int bulb = 0; bulb < 2; bulb++) ...[
                      if (bulb == 1) const SizedBox(height: 5),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? Color.lerp(const Color(0xFF450000), _raceRed, 0.35 + 0.65 * v)
                              : const Color(0xFF1E1212),
                          border: Border.all(
                            color: active
                                ? const Color(0xFFFF8674).withValues(alpha: 0.85 * v)
                                : Colors.white.withValues(alpha: 0.07),
                            width: 1.2,
                          ),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: _raceRed.withValues(alpha: 0.9 * v),
                                    blurRadius: 16 * v,
                                    spreadRadius: 2.5 * v,
                                  ),
                                  BoxShadow(
                                    color: _f1RedDeep.withValues(alpha: 0.55 * v),
                                    blurRadius: 30 * v,
                                    spreadRadius: 5 * v,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }

  /// Sharp red-orange bottom bar matching the reference splash dash,
  /// expanding with RPM progress as lights ignite.
  Widget _buildRpmDash() {
    final activeLightsCount = _lightsOn.where((e) => e).length;
    final progress = _lightsOut
        ? 1.0
        : (0.18 + (activeLightsCount / _numLights) * 0.72).clamp(0.18, 0.95);

    return SizedBox(
      width: 168,
      height: 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 168,
            height: 2,
            color: Colors.white.withValues(alpha: 0.08),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: _lightsOut ? 92 : 168 * progress,
            height: 3,
            decoration: BoxDecoration(
              color: _raceRed,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: _raceRed.withValues(alpha: _lightsOut ? 0.95 : 0.6),
                  blurRadius: _lightsOut ? 14 : 8,
                  spreadRadius: _lightsOut ? 1.5 : 0.5,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTERS
// =============================================================================

/// Draws the crisp spinning 5-spoke F1 wheel-rim "O" matching the brand logo.
class _WheelRimPainter extends CustomPainter {
  final double angle;
  final Color arcColor;
  final double arcStartAngle;
  final double arcSweepAngle;
  final bool glowArc;
  final Color hubColor;

  _WheelRimPainter({
    required this.angle,
    required this.arcColor,
    required this.arcStartAngle,
    required this.arcSweepAngle,
    required this.glowArc,
    required this.hubColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.49;
    final tireInnerR = size.width * 0.34;
    final spokeR = size.width * 0.285;

    // 1. Thick pure-white tire outer ring
    final outerRingPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerR, outerRingPaint);

    // 2. Dark matte interior rim void
    final innerBgPaint = Paint()
      ..color = const Color(0xFF141416)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, tireInnerR, innerBgPaint);

    // 3. Thin dark inner lip for contrast
    final innerLipPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, tireInnerR - 1.5, innerLipPaint);

    // 4. Spinning compound arc + 5 spokes
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final arcRadius = (outerR + tireInnerR) / 2;
    if (glowArc) {
      final glowPaint = Paint()
        ..color = arcColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: arcRadius),
        arcStartAngle,
        arcSweepAngle,
        false,
        glowPaint,
      );
    }

    // Tire compound arc (matches Pirelli-style soft red / hard white ring)
    final arcPaint = Paint()
      ..color = arcColor == Colors.white ? const Color(0xFF18181B) : arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: arcRadius),
      arcStartAngle,
      arcSweepAngle,
      false,
      arcPaint,
    );

    // Subtle secondary rim accent notch opposite the main arc
    if (arcColor == Colors.white) {
      final subtleWhiteArc = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: arcRadius),
        arcStartAngle + math.pi + 0.15,
        math.pi * 0.65,
        false,
        subtleWhiteArc,
      );
    }

    // 5 crisp metallic-white wheel spokes
    final spokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + (i * 2 * math.pi / 5);
      canvas.drawLine(
        Offset.zero,
        Offset(math.cos(a) * spokeR, math.sin(a) * spokeR),
        spokePaint,
      );
    }

    // Red center-lock wheel nut
    canvas.drawCircle(
      Offset.zero,
      size.width * 0.08,
      Paint()..color = hubColor,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WheelRimPainter old) =>
      old.angle != angle || old.glowArc != glowArc || old.arcColor != arcColor;
}

/// Subtle sweeping F1 circuit curve drawn across the background (from reference)
class _TrackOutlinePainter extends CustomPainter {
  final double progress;
  final double pulse;
  final Color baseColor;
  final Color accentColor;

  _TrackOutlinePainter({
    required this.progress,
    required this.pulse,
    required this.baseColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(-w * 0.08, h * 0.59)
      ..cubicTo(w * 0.12, h * 0.55, w * 0.28, h * 0.59, w * 0.36, h * 0.61)
      ..cubicTo(w * 0.56, h * 0.53, w * 0.72, h * 0.43, w * 1.06, h * 0.47);

    final lowerPath = Path()
      ..moveTo(-w * 0.05, h * 0.84)
      ..cubicTo(w * 0.24, h * 0.96, w * 0.72, h * 0.94, w * 1.08, h * 0.74);

    for (final p in [path, lowerPath]) {
      final metrics = p.computeMetrics();
      for (final metric in metrics) {
        final extract = metric.extractPath(0, metric.length * progress);
        final stroke = Paint()
          ..color = Color.lerp(baseColor, accentColor, pulse * 0.45)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(extract, stroke);

        // Glowing racing telemetry dot racing along the curve
        if (progress > 0.05 && progress < 1.0) {
          final tangent = metric.getTangentForOffset(metric.length * progress);
          if (tangent != null) {
            canvas.drawCircle(
              tangent.position,
              4.0,
              Paint()
                ..color = accentColor
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
            );
            canvas.drawCircle(
              tangent.position,
              2.2,
              Paint()..color = Colors.white,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrackOutlinePainter old) =>
      old.progress != progress || old.pulse != pulse;
}

/// Diagonal racing speed streaks tearing across the canvas
class _SpeedStreaksPainter extends CustomPainter {
  final double loopValue;
  final double intensity;
  final Color raceRed;

  _SpeedStreaksPainter({
    required this.loopValue,
    required this.intensity,
    required this.raceRed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final streaks = [
      (y: 0.16, len: 0.28, offset: 0.0, red: true, alpha: 0.22, width: 1.4),
      (y: 0.24, len: 0.18, offset: 0.45, red: false, alpha: 0.09, width: 1.0),
      (y: 0.37, len: 0.22, offset: 0.72, red: true, alpha: 0.14, width: 1.2),
      (y: 0.67, len: 0.25, offset: 0.28, red: false, alpha: 0.08, width: 1.0),
      (y: 0.78, len: 0.30, offset: 0.62, red: true, alpha: 0.18, width: 1.5),
    ];

    for (final s in streaks) {
      final t = (loopValue + s.offset) % 1.0;
      final startX = -size.width * 0.4 + t * (size.width * 1.8);
      final y = size.height * s.y;
      final length = size.width * s.len;

      final paint = Paint()
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            (s.red ? raceRed : Colors.white).withValues(alpha: s.alpha * intensity),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(startX, y, length, 2));

      canvas.drawLine(Offset(startX, y), Offset(startX + length, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SpeedStreaksPainter old) =>
      old.loopValue != loopValue || old.intensity != intensity;
}

/// Expanding red impact shockwave ring when BOX BOX slams into place
class _ShockwavePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ShockwavePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);
    final radius = size.width * (0.12 + progress * 0.72);
    final alpha = (1.0 - progress).clamp(0.0, 1.0) * 0.55;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * (1 - progress) + 0.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ShockwavePainter old) =>
      old.progress != progress;
}

/// Dramatic horizontal laser sweep on LIGHTS OUT
class _LightsOutBurstPainter extends CustomPainter {
  final double progress;
  final Color color;

  _LightsOutBurstPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height * 0.46;
    final halfW = size.width * 0.65 * progress;
    final alpha = (1.0 - progress).clamp(0.0, 1.0);

    final rect = Rect.fromLTRB(
      size.width / 2 - halfW,
      centerY - 2,
      size.width / 2 + halfW,
      centerY + 2,
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            color.withValues(alpha: alpha * 0.85),
            Colors.white.withValues(alpha: alpha * 0.9),
            color.withValues(alpha: alpha * 0.85),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _LightsOutBurstPainter old) =>
      old.progress != progress;
}
