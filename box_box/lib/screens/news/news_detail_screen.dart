import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/caching/image_cache_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../models/news_model.dart';
import '../../widgets/common/stitch_primitives.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsModel news;

  const NewsDetailScreen({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.black,
            expandedHeight: 250,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: StitchIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                onTap: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: StitchIconButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Share',
                  onTap: () {
                    Share.share(
                      '${news.title}\n\n'
                      'Read more on BOX BOX — your ultimate motorsport companion app!\n\n'
                      '📱 Download BOX BOX on Android:\n'
                      'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: news.imageUrl != null && news.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: news.imageUrl!,
                      cacheManager: BoxBoxImageCache.mediaCache,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.backgroundElevated),
                      errorWidget: (_, __, ___) => Image.asset(
                        'assets/images/hero_f1.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      'assets/images/hero_f1.png',
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.f1Red.withValues(alpha: 0.2),
                          border: Border.all(color: AppColors.f1Red, width: 1),
                        ),
                        child: Text(
                          news.category.toUpperCase(),
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.f1Red,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(news.createdAt).toUpperCase(),
                        style: AppTypography.monoSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    news.title.toUpperCase(),
                    style: AppTypography.headlineLarge.copyWith(
                      fontSize: 28,
                      height: 1.08,
                      color: Colors.white,
                    ),
                  ),
                  if (news.author != null && news.author!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'BY ${news.author!.toUpperCase()}',
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.racingGold,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 20),
                  if (news.summary.isNotEmpty) ...[
                    Text(
                      news.summary,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    news.body,
                    style: AppTypography.bodyLarge.copyWith(
                      color: const Color(0xFFD6D4CF),
                      fontWeight: FontWeight.w400,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
