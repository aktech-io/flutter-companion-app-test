import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/profile_service.dart';

final profileServiceProvider = Provider((ref) => ProfileService());

final profileProvider =
    FutureProvider.autoDispose<ProfileResponse>((ref) async {
  final service = ref.read(profileServiceProvider);
  return service.getProfile();
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => const LoadingIndicator(message: 'Loading profile...'),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(profileProvider),
      ),
      data: (profile) => _buildProfile(profile),
    );
  }

  Widget _buildProfile(ProfileResponse profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Avatar + Name
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary,
            child: Text(
              profile.fullName[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryForeground,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.fullName,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              profile.role.replaceAll('_', ' '),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Info Card
          Card(
            child: Column(
              children: [
                _infoTile(Icons.email_outlined, 'Email', profile.email,
                    verified: profile.emailVerified),
                const Divider(height: 1),
                _infoTile(Icons.phone_outlined, 'Phone', profile.phone,
                    verified: profile.phoneVerified),
                const Divider(height: 1),
                _infoTile(Icons.badge_outlined, 'Employee ID',
                    profile.eaEmployeeId ?? 'N/A'),
                if (profile.telebirrPhone != null) ...[
                  const Divider(height: 1),
                  _infoTile(
                      Icons.account_balance_wallet_outlined,
                      'Telebirr',
                      profile.telebirrPhone!),
                ],
                const Divider(height: 1),
                _infoTile(Icons.security, '2FA',
                    profile.totpEnabled ? 'Enabled' : 'Disabled'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined,
                      color: AppColors.secondary),
                  title: const Text('Edit Profile'),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.mutedForeground),
                  onTap: () => _showEditProfile(profile),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline,
                      color: AppColors.secondary),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.mutedForeground),
                  onTap: () => _showChangePassword(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout,
                      color: AppColors.destructive),
                  title: const Text('Logout',
                      style: TextStyle(color: AppColors.destructive)),
                  onTap: () =>
                      ref.read(authProvider.notifier).logout(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value,
      {bool? verified}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.mutedForeground, size: 20),
      title: Text(label,
          style: const TextStyle(
              fontSize: 12, color: AppColors.mutedForeground)),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.foreground)),
          ),
          if (verified != null)
            Icon(
              verified ? Icons.verified : Icons.warning_amber,
              size: 16,
              color: verified ? AppColors.success : AppColors.warning,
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
            const Text('Edit Profile',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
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
            const Text('Change Password',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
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
