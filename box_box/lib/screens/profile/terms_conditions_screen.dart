// =============================================================================
// BOX BOX — Terms & Conditions Screen
// =============================================================================
// Displays terms of use and trademark disclaimers required for Play Store.
// Built with BOX BOX Stitch design system typography and sharp 0px geometry.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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
          'TERMS & CONDITIONS',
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
              title: '1. ACCEPTANCE OF TERMS',
              content:
                  'By downloading, installing, or using BOX BOX, you agree to be bound by these Terms and Conditions. '
                  'If you do not agree, please uninstall the application and stop using our services.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '2. INTELLECTUAL PROPERTY & DISCLAIMER',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BOX BOX is an UNOFFICIAL, community-driven fan application. This app is not affiliated with, endorsed by, or associated with Formula 1 companies, FOM, FIA, or any racing team.',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildAlertBox(
                    'IMPORTANT IP NOTICE:\n'
                    'F1, FORMULA ONE, FORMULA 1, FIA FORMULA ONE WORLD CHAMPIONSHIP, GRAND PRIX, and related marks are trademarks of Formula One Licensing B.V. and the Fédération Internationale de l\'Automobile (FIA).\n\n'
                    'All third-party logos, team names, driver names, race schedules, and editorial assets belong to their respective owners. No infringement is intended.\n\n'
                    'External sports data and editorial images displayed in BOX BOX are retrieved from third-party APIs and CDNs strictly for informational, editorial, and fan-reporting purposes.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '3. USER ACCOUNTS & SECURITY',
              content:
                  'You are responsible for keeping your sign-in credentials confidential and for activity under your account. '
                  'You may delete your account anytime from Profile → DELETE ACCOUNT.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '4. SERVICE AVAILABILITY & ADVERTISING',
              content:
                  'BOX BOX fetches schedules, standings, and results from third-party public APIs and displays ads via Google AdMob to keep the app free. '
                  'The app is provided "as is" and "as available" without warranty of uninterrupted uptime or real-time accuracy.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '5. USER CONDUCT & ACCEPTABLE USE',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('When using BOX BOX, you agree not to:', style: AppTypography.bodyMedium),
                  const SizedBox(height: 12),
                  _buildBulletPoint('Abuse the Service', 'Reverse engineer, exploit, or scrape application APIs or backend services.'),
                  _buildBulletPoint('Falsify Identity', 'Create accounts with malicious intent or impersonate others.'),
                  _buildBulletPoint('Harmful Activity', 'Attempt to bypass security controls or access other users\' data.'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '6. LIMITATION OF LIABILITY',
              content:
                  'To the maximum extent permitted by law, BOX BOX and its developers shall not be liable for any direct, indirect, incidental, or consequential damages arising from use of the application.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '7. CHANGES TO THESE TERMS',
              content:
                  'We may update these Terms & Conditions at any time. Continued use after updates are posted constitutes acceptance of the revised terms.',
            ),
            const SizedBox(height: 14),
            _buildSection(
              title: '8. CONTACT INFORMATION',
              content:
                  'Questions, bug reports, or takedown/legal requests can be sent through Profile → Contact Us or to engineerplays127@gmail.com.',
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
                'BOX BOX SERVICE AGREEMENT',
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
            'These Terms & Conditions outline the rules, disclaimers, and responsibilities for using BOX BOX.',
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
          const Icon(Icons.warning_amber_rounded, color: AppColors.f1Red, size: 20),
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
