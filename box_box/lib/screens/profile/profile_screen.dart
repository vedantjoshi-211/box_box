// =============================================================================
// BOX BOX — Profile Screen
// =============================================================================
// Shows account information, notification toggle, and sign-out button.
// Accessible from the home app bar profile avatar.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/caching/image_cache_manager.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../providers/timezone_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/stitch_primitives.dart';
import '../auth/login_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import 'contact_us_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  bool _isSigningOut = false;
  bool _isDeletingAccount = false;
  bool _notificationsEnabled = true;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
    _loadPrefsAndInfo();
  }

  Future<void> _loadPrefsAndInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      if (!mounted) return;
      setState(() {
        _appVersion = info.version;
        _notificationsEnabled =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      });
    } catch (_) {}
  }

  void _showTimezonePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.border, width: 1.5),
      ),
      builder: (ctx) => Consumer(
        builder: (_, ref, __) {
          final current = ref.watch(timezoneProvider);
          final nowUtc = getAppNow();
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    border: Border(bottom: BorderSide(color: AppColors.border, width: 1.5)),
                  ),
                  child: Text('SELECT TIMEZONE', style: AppTypography.headlineSmall),
                ),
                ...AppTimezone.values.map((tz) {
                  final selected = tz == current;
                  return ListTile(
                    onTap: () {
                      ref.read(timezoneProvider.notifier).setTimezone(tz);
                      Navigator.pop(ctx);
                    },
                    title: Text(
                      tz.displayName.toUpperCase(),
                      style: AppTypography.titleMedium.copyWith(
                        color: selected ? AppColors.racingGold : Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      tz.tzName ?? 'Device local timezone',
                      style: AppTypography.monoSmall.copyWith(fontSize: 10),
                    ),
                    trailing: Text(
                      formatDateTimeInZone(nowUtc, tz, 'EEE HH:mm').toUpperCase(),
                      style: AppTypography.monoSmall.copyWith(
                        color: selected ? AppColors.racingGold : AppColors.textSecondary,
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _clearImageCache() async {
    await BoxBoxImageCache.clearAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Image cache cleared'),
        backgroundColor: AppColors.backgroundElevated,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  User? get _user => FirebaseAuth.instance.currentUser;

  String get _displayName {
    if (_user?.displayName != null && _user!.displayName!.isNotEmpty) {
      return _user!.displayName!;
    }
    final email = _user?.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'F1 Fan';
  }

  String get _initials {
    final name = _displayName;
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'F';
  }

  bool get _isGoogleAccount {
    return _user?.providerData.any((p) => p.providerId == 'google.com') ?? false;
  }

  String get _memberSince {
    final created = _user?.metadata.creationTime;
    if (created == null) return 'Unknown';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[created.month - 1]} ${created.year}';
  }

  Future<void> _handleSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: AppColors.f1Red.withValues(alpha: 0.4), width: 1),
        ),
        title: Text('Sign Out?', style: AppTypography.headlineSmall),
        content: Text(
          'You will be signed out of your BOX BOX account.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.f1Red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('SIGN OUT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSigningOut = true);
    try {
      await AuthService.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSigningOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-out failed: $e'), backgroundColor: AppColors.f1Red),
        );
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: AppColors.f1Red.withValues(alpha: 0.6), width: 1.5),
        ),
        title: Text('DELETE ACCOUNT?', style: AppTypography.headlineSmall),
        content: Text(
          'This will permanently delete your BOX BOX account, '
          'deregister push notifications for this account, and remove your '
          'local notification preferences. This action cannot be undone.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.f1Red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'DELETE FOREVER',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeletingAccount = true);
    final error = await AuthService.deleteAccount();
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      return;
    }

    setState(() => _isDeletingAccount = false);
    final extraHint = error.contains('sign out') && _isGoogleAccount
        ? ' (Re-authenticate with Google.)'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$error$extraHint'),
        backgroundColor: AppColors.f1Red,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: AppColors.backgroundPrimary,
              expandedHeight: 220,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: _buildProfileHeroHeader(),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: AppColors.divider),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    // Account Info Card
                    _buildSectionCard(
                      title: 'ACCOUNT',
                      icon: Icons.person_outline,
                      children: [
                        _buildInfoRow(Icons.email_outlined, 'Email', _user?.email ?? '-'),
                        const Divider(color: AppColors.divider, height: 1),
                        _buildInfoRow(Icons.calendar_month_outlined, 'Member Since', _memberSince),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Support Card
                    _buildSectionCard(
                      title: 'SUPPORT',
                      icon: Icons.help_outline,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ContactUsScreen()),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.f1Red.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  child: const Icon(
                                    Icons.support_agent,
                                    color: AppColors.f1Red,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Contact Us', style: AppTypography.titleMedium),
                                      Text(
                                        'Get help or report an issue',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Preferences & Storage Card
                    _buildSectionCard(
                      title: 'PREFERENCES & DATA',
                      icon: Icons.tune,
                      children: [
                        InkWell(
                          onTap: _showTimezonePicker,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  color: AppColors.racingGold.withValues(alpha: 0.14),
                                  child: const Icon(Icons.public, color: AppColors.racingGold, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Session Timezone', style: AppTypography.titleMedium),
                                      Text(
                                        ref.watch(timezoneProvider).displayName.toUpperCase(),
                                        style: AppTypography.monoSmall.copyWith(
                                          color: AppColors.racingGold,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                              ],
                            ),
                          ),
                        ),
                        const Divider(color: AppColors.divider, height: 1),
                        InkWell(
                          onTap: () => openAppSettings(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  color: AppColors.f1Red.withValues(alpha: 0.14),
                                  child: const Icon(Icons.notifications_outlined, color: AppColors.f1Red, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Race Alerts', style: AppTypography.titleMedium),
                                      Text(
                                        _notificationsEnabled ? 'Enabled — tap to manage' : 'Blocked — tap to enable',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                StitchBadge(
                                  label: _notificationsEnabled ? 'ON' : 'OFF',
                                  borderColor: _notificationsEnabled ? AppColors.tealAccent : AppColors.f1Red,
                                  textColor: _notificationsEnabled ? AppColors.tealAccent : AppColors.f1Red,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(color: AppColors.divider, height: 1),
                        InkWell(
                          onTap: _clearImageCache,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  color: AppColors.backgroundElevated,
                                  child: const Icon(Icons.cleaning_services_outlined, color: AppColors.textSecondary, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Clear Image Cache', style: AppTypography.titleMedium),
                                      Text(
                                        SyncManager.instance.lastOverallSyncUtc != null
                                            ? 'Last synced ${timeago.format(SyncManager.instance.lastOverallSyncUtc!.toLocal())}'
                                            : 'Offline data stored locally',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.delete_outline, size: 18, color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Legal Card
                    _buildSectionCard(
                      title: 'LEGAL',
                      icon: Icons.gavel_outlined,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.f1Red.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  child: const Icon(
                                    Icons.privacy_tip_outlined,
                                    color: AppColors.f1Red,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Privacy Policy', style: AppTypography.titleMedium),
                                      Text(
                                        'Your data rights & rules',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                              ],
                            ),
                          ),
                        ),
                        const Divider(color: AppColors.divider, height: 1),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const TermsConditionsScreen()),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.f1Red.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  child: const Icon(
                                    Icons.description_outlined,
                                    color: AppColors.f1Red,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Terms & Conditions', style: AppTypography.titleMedium),
                                      Text(
                                        'User agreement & disclaimers',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Sign Out Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.f1Red,
                          side: const BorderSide(color: AppColors.f1Red, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                        ),
                        icon: _isSigningOut
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2),
                              )
                            : const Icon(Icons.logout, size: 20),
                        label: Text(
                          _isSigningOut ? 'SIGNING OUT...' : 'SIGN OUT',
                          style: AppTypography.labelLarge.copyWith(color: AppColors.f1Red, letterSpacing: 2.0),
                        ),
                        onPressed: (_isSigningOut || _isDeletingAccount) ? null : _handleSignOut,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Delete Account Button (Google Play requirement)
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textTertiary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                        icon: _isDeletingAccount
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  color: AppColors.f1Red,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.delete_forever_outlined, size: 18, color: AppColors.textTertiary),
                        label: Text(
                          _isDeletingAccount ? 'DELETING ACCOUNT...' : 'DELETE ACCOUNT',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.textTertiary,
                            letterSpacing: 1.4,
                          ),
                        ),
                        onPressed: (_isSigningOut || _isDeletingAccount) ? null : _handleDeleteAccount,
                      ),
                    ),

                    const SizedBox(height: 32),

                    ClipRRect(
                      borderRadius: BorderRadius.zero,
                      child: Image.asset(
                        'assets/images/icon.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'BOX BOX  v$_appVersion',
                      style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Everything before and after lights out.',
                      style: AppTypography.bodySmall.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                          ),
                          child: Text(
                            'Privacy Policy',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('•', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TermsConditionsScreen()),
                          ),
                          child: Text(
                            'Terms & Conditions',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeroHeader() {
    final photoUrl = _user?.photoURL;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0000), Color(0xFF070707)],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Avatar
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.f1Red, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.f1Red.withValues(alpha: 0.35),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipOval(
                child: photoUrl != null
                    ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, s) => _buildInitialsAvatar(),
                      )
                    : _buildInitialsAvatar(),
              ),
            ),
            const SizedBox(height: 12),
            // Display Name
            Text(
              _displayName.toUpperCase(),
              style: GoogleFonts.titilliumWeb(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar() {
    return Container(
      color: const Color(0xFF1A0000),
      child: Center(
        child: Text(
          _initials,
          style: GoogleFonts.titilliumWeb(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppColors.f1Red,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, color: AppColors.f1Red, size: 16),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.f1Red,
                    letterSpacing: 2.0,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textTertiary, size: 18),
          const SizedBox(width: 12),
          Text(label, style: AppTypography.bodyMedium),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: AppTypography.bodyMedium.copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
