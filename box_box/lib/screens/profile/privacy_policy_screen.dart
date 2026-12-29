// =============================================================================
// BOX BOX — Privacy Policy Screen
// =============================================================================
// Displays the privacy policy terms required for Play Store publication.
// Built with BOX BOX Stitch design system typography and sharp 0px geometry.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'PRIVACY POLICY',
          style: AppTypography.headlineSmall.copyWith(letterSpacing: 1.4),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(height: 2, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 20),
            _buildSection(
              title: '1. INTRODUCTION',
              content:
                  'BOX BOX ("we", "us", or "our") is an unofficial, fan-built motorsport companion app. '
                  'We respect your privacy and are committed to protecting the personal data you share with us. '
                  'This Privacy Policy explains what data is collected, how it is used, and your choices regarding deletion.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '2. INFORMATION WE COLLECT',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'We collect only the information needed to operate and improve BOX BOX:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint(
                    'Account Credentials',
                    'When you sign in via email/password or Google Sign-In, Firebase Authentication stores your email address, display name, profile photo URL (Google only), and unique user ID (UID).',
                  ),
                  _buildBulletPoint(
                    'Device & Notification Tokens',
                    'To deliver breaking news and race alerts, we store your Firebase Cloud Messaging (FCM) push token, platform, and app version.',
                  ),
                  _buildBulletPoint(
                    'Usage, Diagnostics & Advertising Data',
                    'Firebase Analytics and Crashlytics collect anonymized interaction events, app performance metrics, and crash stack traces. Google AdMob may process your Advertising ID, approximate IP-based region, and ad-interaction data to display ads.',
                  ),
                  _buildBulletPoint(
                    'Local Offline Storage',
                    'Race schedules, standings, driver data, news articles, and notification preferences are cached locally on your device using SQLite and SharedPreferences for fast offline access.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '3. HOW WE USE YOUR INFORMATION',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your data is used strictly to provide and maintain core features:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint('Authentication', 'To sign you in and scope your local preferences per account.'),
                  _buildBulletPoint('Push Notifications', 'To deliver news alerts and race reminders you opt into.'),
                  _buildBulletPoint('Stability & Analytics', 'To diagnose crashes, measure feature usage, and improve reliability.'),
                  _buildBulletPoint('Advertising', 'To display banner or interstitial ads via Google AdMob that support free access to the app.'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '4. THIRD-PARTY SERVICES & SDKS',
              content:
                  'BOX BOX relies on third-party SDKs and APIs that process data under their own privacy policies:\n\n'
                  '• Google Play Services\n'
                  '• Google AdMob (google_mobile_ads — ad delivery & Advertising ID)\n'
                  '• Firebase Authentication (user login)\n'
                  '• Firebase Cloud Messaging (push notification delivery)\n'
                  '• Firebase Analytics (usage metrics)\n'
                  '• Firebase Crashlytics (crash reporting)\n'
                  '• OpenF1 API (public motorsport schedules, standings & results)\n'
                  '• Cloudinary CDN (hosting images for editorial news posts)\n\n'
                  'Users in the EEA, UK, or regions with ad-consent laws may also manage ad personalization preferences in their device settings (Google → Ads).',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '5. DATA RETENTION & ACCOUNT DELETION',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'We retain account information only while your account remains active. You can delete your account directly inside the app at any time:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildAlertBox(
                    'Delete your account instantly in-app:\n'
                    'Go to Profile → DELETE ACCOUNT to permanently remove your Firebase account, deregister your push token, and clear local account-scoped preferences.\n\n'
                    'Prefer email? You can also request deletion via Profile → Contact Us and your data will be removed within 7 business days.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '6. CHILDREN\'S PRIVACY',
              content:
                  'BOX BOX is not directed to children under 13. We do not knowingly collect personal information from children under 13. If you believe a child under 13 has provided personal data, please contact us so we can delete it promptly.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '7. CHANGES TO THIS POLICY',
              content:
                  'We may update this Privacy Policy from time to time. Changes take effect once posted on this page and reflected in the effective date below.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '8. CONTACT US',
              content:
                  'Questions or privacy requests? Reach us via Profile → Contact Us or email engineerplays127@gmail.com.',
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 22, color: AppColors.f1Red),
              const SizedBox(width: 10),
              Text(
                'BOX BOX OFFICIAL POLICY',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.f1Red,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This Privacy Policy describes how BOX BOX collects, stores, uses, and deletes user data.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('EFFECTIVE DATE', style: AppTypography.monoSmall),
              Text(
                'DECEMBER 29, 2026',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, String? content, Widget? child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.headlineSmall.copyWith(fontSize: 18, letterSpacing: 0.6),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          if (content != null)
            Text(content, style: AppTypography.bodyMedium.copyWith(height: 1.5)),
          ?child,
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6, right: 8),
            child: Icon(Icons.square, size: 5, color: AppColors.f1Red),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTypography.bodyMedium.copyWith(height: 1.45),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertBox(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.f1Red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.f1Red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(color: Colors.white, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
