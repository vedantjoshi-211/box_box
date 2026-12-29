// =============================================================================
// BOX BOX — Contact Us Screen
// =============================================================================
// Displays support information and allows users to contact the developer.
// Built with BOX BOX design patterns and typography.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';

// Support contact — defined once here so it's easy to update
const String kSupportEmail = 'engineerplays127@gmail.com';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  Future<void> _launchEmail(BuildContext context) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: kSupportEmail,
      queryParameters: {
        'subject': 'BOX BOX App Support',
      },
    );
    try {
      await launchUrl(emailLaunchUri);
    } catch (e) {
      debugPrint('Could not launch email: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open email app. Please email us at $kSupportEmail'),
            backgroundColor: AppColors.f1Red,
          ),
        );
      }
    }
  }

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
          'CONTACT US',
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
            const SizedBox(height: 24),
            _buildSupportSection(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.f1Red,
                  borderRadius: BorderRadius.zero,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'GET IN TOUCH',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.f1Red,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'We love hearing from fellow F1 fans! Whether you have a feature request, found a bug, or just want to chat about the latest race, our inbox is always open.',
            style: AppTypography.bodyMedium.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.f1Red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent,
              size: 48,
              color: AppColors.f1Red,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'DIRECT SUPPORT',
            style: AppTypography.headlineSmall.copyWith(letterSpacing: 1.0),
          ),
          const SizedBox(height: 12),
          Text(
            'Our support team will get back to you as quickly as possible. For account deletions or technical issues, please include your display name in the email.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
              icon: const Icon(Icons.email),
              label: Text(
                'EMAIL US',
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              onPressed: () => _launchEmail(context),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Typical response time: 2–3 business days.',
            style: AppTypography.labelMedium.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}
