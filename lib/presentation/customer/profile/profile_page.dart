import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).user;
    final locale = ref.watch(localeProvider);

    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.profile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(children: [
          // Avatar
          Center(child: Column(children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
              child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            const SizedBox(height: 16),
            Text(user.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(user.email, style: TextStyle(color: AppColors.onSurfaceMuted)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppSizes.radiusFull)),
              child: Text(user.role.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
            ),
          ])),
          const SizedBox(height: 32),

          // Language toggle
          _SettingsTile(
            icon: Icons.language_rounded,
            title: l10n.language,
            trailing: ToggleButtons(
              isSelected: [locale.languageCode == 'id', locale.languageCode == 'en'],
              onPressed: (i) => ref.read(localeProvider.notifier).state = Locale(i == 0 ? 'id' : 'en'),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              selectedColor: AppColors.primary,
              fillColor: AppColors.primary.withValues(alpha: 0.15),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 36),
              children: const [Text('ID'), Text('EN')],
            ),
          ),
          const SizedBox(height: 8),

          // Edit profile
          _SettingsTile(icon: Icons.edit_rounded, title: l10n.editProfile, onTap: () => _showEditProfileDialog(context, ref, user)),
          const SizedBox(height: 8),

          // Logout
          _SettingsTile(
            icon: Icons.logout_rounded,
            title: l10n.logout,
            iconColor: AppColors.error,
            titleColor: AppColors.error,
            onTap: () async {
              final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.surface,
                title: Text(l10n.logout),
                content: Text(l10n.logoutConfirm),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                    child: Text(l10n.logout),
                  ),
                ],
              ));
              if (confirm == true) {
                await ref.read(authStateProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              }
            },
          ),
          const SizedBox(height: 32),
          Text(l10n.appVersion('1.0.0'), style: TextStyle(color: AppColors.onSurfaceDisabled, fontSize: 12)),
        ]),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: AppSizes.lg,
          right: AppSizes.lg,
          top: AppSizes.lg,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Profil', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Nomor Telepon'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final updatedUser = user.copyWith(
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                    );
                    await ref.read(authStateProvider.notifier).updateProfile(updatedUser);
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                child: const Text('Simpan Perubahan'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsTile({required this.icon, required this.title, this.trailing, this.onTap, this.iconColor, this.titleColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
        child: Row(children: [
          Icon(icon, color: iconColor ?? AppColors.onSurfaceMuted, size: 22),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: TextStyle(color: titleColor ?? AppColors.onSurface, fontSize: 15, fontWeight: FontWeight.w500))),
          if (trailing != null) trailing! else if (onTap != null) const Icon(Icons.chevron_right_rounded, color: AppColors.onSurfaceMuted),
        ]),
      ),
    );
  }
}
