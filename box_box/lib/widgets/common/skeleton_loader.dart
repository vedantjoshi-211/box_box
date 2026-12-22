// =============================================================================
// BOX BOX — Brutalistic 0px Skeleton Loaders (First-Load Only)
// =============================================================================
// Shown ONLY when no local SQLite data exists yet. Never replaces existing
// cached content during background Stale-While-Revalidate refreshes.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class StitchSkeletonBlock extends StatefulWidget {
  final double? width;
  final double height;
  final EdgeInsetsGeometry margin;

  const StitchSkeletonBlock({
    super.key,
    this.width,
    required this.height,
    this.margin = EdgeInsets.zero,
  });

  @override
  State<StitchSkeletonBlock> createState() => _StitchSkeletonBlockState();
}

class _StitchSkeletonBlockState extends State<StitchSkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final color = Color.lerp(
          const Color(0xFF17171B),
          const Color(0xFF25252C),
          _controller.value,
        )!;
        return Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          color: color,
        );
      },
    );
  }
}

/// Skeleton card for a list row (standings, news, schedule).
class StitchSkeletonCard extends StatelessWidget {
  final double height;

  const StitchSkeletonCard({super.key, this.height = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StitchSkeletonBlock(width: 110, height: 12),
          const SizedBox(height: 10),
          StitchSkeletonBlock(height: height - 52),
        ],
      ),
    );
  }
}
