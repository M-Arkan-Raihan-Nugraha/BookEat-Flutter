import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../providers/reservation_provider.dart';
import '../../../data/models/restaurant_model.dart' as import_model;

final selectedRestaurantIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

class MerchantDashboardPage extends ConsumerWidget {
  const MerchantDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).user;
    if (user == null) return const SizedBox();

    final myRestaurantsAsync = ref.watch(myRestaurantsProvider(user.id));
    final selectedIndex = ref.watch(selectedRestaurantIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.merchantDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_rounded),
            tooltip: 'Tambah Restoran',
            onPressed: () => _showRestaurantDialog(context, ref, user.id),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authStateProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: myRestaurantsAsync.when(
        data: (restaurants) {
          if (restaurants.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.store_outlined, size: 64, color: AppColors.onSurfaceMuted),
                  const SizedBox(height: 16),
                  const Text('Belum ada restoran.', style: TextStyle(color: AppColors.onSurfaceMuted)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showRestaurantDialog(context, ref, user.id),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Restoran Baru'),
                  ),
                ],
              ),
            );
          }

          // Ensure index is within bounds
          final safeIndex = selectedIndex >= restaurants.length ? 0 : selectedIndex;
          final restaurant = restaurants[safeIndex];
          final statsAsync = ref.watch(merchantStatsProvider(restaurant.id));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Restaurant Selector
                if (restaurants.length > 1) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: safeIndex,
                        items: List.generate(
                          restaurants.length,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text(restaurants[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        onChanged: (val) {
                          if (val != null) ref.read(selectedRestaurantIndexProvider.notifier).state = val;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Restaurant Details & Actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(restaurant.name, style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 4),
                          Text(restaurant.address, style: const TextStyle(color: AppColors.onSurfaceMuted)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                      onPressed: () => _showRestaurantDialog(context, ref, user.id, restaurant: restaurant),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                      onPressed: () => _confirmDelete(context, ref, restaurant),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stats cards
                statsAsync.when(
                  data: (stats) => Row(children: [
                    Expanded(child: _StatCard(icon: Icons.calendar_today_rounded, label: l10n.todayBookings, value: '${stats['todayBookings']}', color: AppColors.primary)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(icon: Icons.pending_actions_rounded, label: l10n.pendingReservations, value: '${stats['pendingCount']}', color: AppColors.warning)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(icon: Icons.payments_rounded, label: l10n.totalRevenue, value: CurrencyFormatter.formatCompact(stats['todayRevenue'] as double), color: AppColors.success)),
                  ]),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Error: $e'),
                ),

                const SizedBox(height: 32),

                // Quick actions
                Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),

                _ActionTile(
                  icon: Icons.book_online_rounded, title: l10n.manageReservations, subtitle: 'Approve, reject, mark seated', color: AppColors.primary,
                  onTap: () => context.push('/merchant/reservations/${restaurant.id}')),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: Icons.restaurant_menu_rounded, title: l10n.manageMenu, subtitle: 'Add/edit menu items & categories', color: Colors.teal,
                  onTap: () => context.push('/merchant/menu/${restaurant.id}')),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: Icons.table_restaurant_rounded, title: l10n.manageTables, subtitle: 'Configure table layout & zones', color: Colors.deepPurple,
                  onTap: () => context.push('/merchant/tables/${restaurant.id}')),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, import_model.RestaurantModel restaurant) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Restoran?'),
        content: Text('Apakah Anda yakin ingin menghapus restoran "${restaurant.name}"? Aksi ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.onSurfaceMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(restaurantRepositoryProvider).deleteRestaurant(restaurant.id);
              ref.read(selectedRestaurantIndexProvider.notifier).state = 0;
              ref.invalidate(myRestaurantsProvider);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showRestaurantDialog(BuildContext context, WidgetRef ref, String userId, {import_model.RestaurantModel? restaurant}) {
    final isEdit = restaurant != null;
    final nameCtrl = TextEditingController(text: restaurant?.name ?? '');
    final descCtrl = TextEditingController(text: restaurant?.description ?? '');
    final addressCtrl = TextEditingController(text: restaurant?.address ?? '');
    final categoryCtrl = TextEditingController(text: restaurant?.category ?? '');
    final coverUrlCtrl = TextEditingController(text: restaurant?.coverUrl ?? '');
    final formKey = GlobalKey<FormState>();

    String selectedOpen = '08:00';
    String selectedClose = '21:00';
    final timeOptions = List.generate(24, (i) => '${i.toString().padLeft(2, '0')}:00');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16, right: 16, top: 24,
        ),
        child: StatefulBuilder(
          builder: (context, setState) => Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Restoran' : 'Tambah Restoran',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Restoran'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Kategori (contoh: Cafe, Resto)'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
                maxLines: 2,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi Singkat'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: coverUrlCtrl,
                decoration: const InputDecoration(labelText: 'URL Gambar Cover (Opsional)'),
              ),
              if (!isEdit) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedOpen,
                        decoration: const InputDecoration(labelText: 'Jam Buka'),
                        items: timeOptions.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                        onChanged: (v) => setState(() => selectedOpen = v!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedClose,
                        decoration: const InputDecoration(labelText: 'Jam Tutup'),
                        items: timeOptions.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                        onChanged: (v) => setState(() => selectedClose = v!),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final repo = ref.read(restaurantRepositoryProvider);
                    if (isEdit) {
                      await repo.updateRestaurant(
                        import_model.RestaurantModel(
                          id: restaurant.id,
                          ownerId: userId,
                          name: nameCtrl.text,
                          description: descCtrl.text,
                          address: addressCtrl.text,
                          category: categoryCtrl.text,
                          isActive: restaurant.isActive,
                          isFeatured: restaurant.isFeatured,
                          createdAt: restaurant.createdAt,
                          coverUrl: coverUrlCtrl.text.isNotEmpty ? coverUrlCtrl.text : restaurant.coverUrl,
                        ),
                      );
                    } else {
                      await repo.createRestaurant(
                        import_model.RestaurantModel(
                          id: '',
                          ownerId: userId,
                          name: nameCtrl.text,
                          description: descCtrl.text,
                          address: addressCtrl.text,
                          category: categoryCtrl.text,
                          isActive: true,
                          isFeatured: false,
                          coverUrl: coverUrlCtrl.text.isNotEmpty ? coverUrlCtrl.text : null,
                          createdAt: DateTime.now(),
                        ),
                        openTime: selectedOpen,
                        closeTime: selectedClose,
                      );
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    ref.invalidate(myRestaurantsProvider);
                  }
                },
                child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Restoran'),
              ),
              const SizedBox(height: 24),
              ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: color.withAlpha(50))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 12),
        Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 11)),
      ]),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withAlpha(38), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            Text(subtitle, style: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 12)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.onSurfaceMuted),
        ]),
      ),
    );
  }
}
