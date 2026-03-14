import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/tier_badge.dart';
import '../../../auth/domain/models/auth_models.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../credits/presentation/providers/credits_provider.dart';
import '../../data/profile_service.dart';

final profileServiceProvider = Provider((ref) => ProfileService());

final profileProvider =
    FutureProvider.autoDispose<ProfileResponse>((ref) async {
  final service = ref.read(profileServiceProvider);
  return service.getProfile();
});

final userStatsProvider =
    FutureProvider.autoDispose<UserStatsResponse>((ref) async {
  final service = ref.read(profileServiceProvider);
  return service.getUserStats();
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const _navy = Color(0xFF1B3A5C);
  static const _navyDark = Color(0xFF142D4A);
  static const _amber = Color(0xFFE8A020);

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final statsAsync = ref.watch(userStatsProvider);
    final authState = ref.watch(authProvider);

    return profileAsync.when(
      loading: () => const LoadingIndicator(message: 'Loading profile...'),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(profileProvider),
      ),
      data: (profile) => _buildProfile(profile, statsAsync, authState),
    );
  }

  Widget _buildProfile(
    ProfileResponse profile,
    AsyncValue<UserStatsResponse> statsAsync,
    AuthState authState,
  ) {
    final initials = profile.fullName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    String memberSince = '';
    try {
      final dt = DateTime.parse(profile.createdAt);
      memberSince = DateFormat('MMM yyyy').format(dt);
    } catch (_) {
      memberSince = 'N/A';
    }

    return Column(
      children: [
        // Navy gradient header
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_navy, _navyDark],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _amber.withValues(alpha: 0.2),
                      border: Border.all(color: _amber, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: GoogleFonts.montserrat(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Name
                  Text(
                    'Capt. ${profile.fullName}',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tier badge
                  if (profile.memberTier != null)
                    TierBadge(
                      tier: memberTierFromString(profile.memberTier!),
                      fontSize: 12,
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flight, size: 12, color: AppColors.mutedForeground),
                        const SizedBox(width: 4),
                        Text(
                          'ALPA Member',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),

        // Stats row (overlapping header)
        Transform.translate(
          offset: const Offset(0, -16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: statsAsync.when(
              loading: () => _buildStatsRow(memberSince, null),
              error: (_, __) => _buildStatsRow(memberSince, null),
              data: (stats) => _buildStatsRow(memberSince, stats),
            ),
          ),
        ),

        // Menu sections
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Account section
                _sectionHeader('Account'),
                _menuCard([
                  _menuTile(
                    icon: Icons.person_outline,
                    label: 'Edit Profile',
                    iconColor: AppColors.secondary,
                    onTap: () => _showEditProfile(profile),
                  ),
                  _menuTile(
                    icon: Icons.lock_outline,
                    label: 'Change Password',
                    iconColor: AppColors.secondary,
                    onTap: () => _showChangePassword(),
                  ),
                  _menuTile(
                    icon: Icons.phone_android,
                    label: 'Linked Telebirr',
                    iconColor: AppColors.telebirr,
                    subtitle: profile.telebirrPhone ?? 'Not linked',
                  ),
                  _menuTile(
                    icon: Icons.people_outline,
                    label: 'My Players',
                    iconColor: AppColors.secondary,
                    onTap: () => context.push('/account/players'),
                  ),
                  if (profile.memberTier == 'COACH')
                    _menuTile(
                      icon: Icons.sports,
                      label: 'My Sessions',
                      iconColor: const Color(0xFF16A34A),
                      onTap: () => context.push('/coach/sessions'),
                    ),
                ]),

                const SizedBox(height: 16),

                // Preferences section
                _sectionHeader('Preferences'),
                _menuCard([
                  _menuTile(
                    icon: Icons.notifications_outlined,
                    label: 'Notification Settings',
                    iconColor: AppColors.secondary,
                    onTap: () => context.push('/account/notification-settings'),
                  ),
                  _menuTile(
                    icon: Icons.language,
                    label: 'Language',
                    iconColor: AppColors.secondary,
                    subtitle: 'English',
                  ),
                  _menuTile(
                    icon: Icons.help_outline,
                    label: 'Help & FAQ',
                    iconColor: AppColors.secondary,
                    onTap: () => context.push('/help'),
                  ),
                ]),

                const SizedBox(height: 16),

                // Payment section
                _sectionHeader('Payment'),
                _menuCard([
                  _creditsMenuItem(),
                  _menuTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'Payment History',
                    iconColor: AppColors.secondary,
                    onTap: () => context.push('/account/transactions'),
                  ),
                ]),

                const SizedBox(height: 16),

                // Danger zone
                _menuCard([
                  _menuTile(
                    icon: Icons.delete_outline,
                    label: 'Delete Account',
                    iconColor: AppColors.destructive,
                    textColor: AppColors.destructive,
                    chevronColor: AppColors.destructive.withValues(alpha: 0.5),
                    onTap: () => _showDeleteConfirmation(),
                  ),
                ]),

                const SizedBox(height: 16),

                // Sign Out button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (mounted) context.go('/login');
                    },
                    icon: const Icon(Icons.logout, size: 16),
                    label: Text(
                      'Sign Out',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.destructive,
                      side: const BorderSide(color: AppColors.destructive),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(String memberSince, UserStatsResponse? stats) {
    return Row(
      children: [
        _statCard('Member Since', memberSince),
        const SizedBox(width: 8),
        _statCard('Total Bookings', stats != null ? '${stats.totalBookings}' : '--'),
        const SizedBox(width: 8),
        _statCard('Total Spent', stats != null ? '${stats.totalSpent} ETB' : '--'),
      ],
    );
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedForeground,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _menuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required Color iconColor,
    String? subtitle,
    Color? textColor,
    Color? chevronColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: textColor ?? AppColors.foreground,
                ),
              ),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  subtitle,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            Icon(
              Icons.chevron_right,
              size: 16,
              color: chevronColor ?? AppColors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }

  Widget _creditsMenuItem() {
    final creditAsync = ref.watch(creditBalanceProvider);
    final subtitle = creditAsync.whenOrNull(
      data: (credits) => 'ETB ${credits.creditBalance}',
    );
    return _menuTile(
      icon: Icons.monetization_on_outlined,
      label: 'Booking Credits',
      iconColor: _amber,
      subtitle: subtitle ?? '--',
      onTap: () => context.push('/account/credit-history'),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(profileServiceProvider).deleteAccount();
                await ref.read(authProvider.notifier).logout();
                if (mounted) context.go('/login');
              } on ApiRequestException catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.userMessage)),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.destructive),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showEditProfile(ProfileResponse profile) {
    final nameCtrl = TextEditingController(text: profile.fullName);
    final emailCtrl = TextEditingController(text: profile.email);
    final phoneCtrl = TextEditingController(text: profile.phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile',
                style: GoogleFonts.montserrat(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 12),
            TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(profileServiceProvider)
                        .updateProfile(
                          fullName: nameCtrl.text,
                          email: emailCtrl.text,
                          phone: phoneCtrl.text,
                        );
                    ref.invalidate(profileProvider);
                    if (ctx.mounted) Navigator.pop(ctx);
                  } on ApiRequestException catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(e.userMessage)),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePassword() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Change Password',
                style: GoogleFonts.montserrat(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current Password')),
            const SizedBox(height: 12),
            TextField(
                controller: newCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'New Password')),
            const SizedBox(height: 12),
            TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Confirm Password')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(profileServiceProvider)
                        .changePassword(
                          currentPassword: currentCtrl.text,
                          newPassword: newCtrl.text,
                          confirmPassword: confirmCtrl.text,
                        );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                            content: Text('Password changed successfully')),
                      );
                    }
                  } on ApiRequestException catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(e.userMessage)),
                      );
                    }
                  }
                },
                child: const Text('Change Password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
