import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/repositories/menu_repository.dart';
import '../../../providers/cart_provider.dart';

final _menuProvider = FutureProvider.family<Map<String, List<MenuItemModel>>, String>((ref, restaurantId) async {
  final repo = MenuRepository();
  final categories = await repo.getCategories(restaurantId);
  final items = await repo.getMenuItems(restaurantId);
  final grouped = <String, List<MenuItemModel>>{};
  for (final cat in categories) {
    grouped[cat.name] = items.where((i) => i.categoryId == cat.id && i.isAvailable).toList();
  }
  return grouped;
});

class PreOrderPage extends ConsumerWidget {
  final String restaurantId, date, timeSlot, tableId, tableLabel;
  final int pax;

  const PreOrderPage({super.key, required this.restaurantId, required this.date, required this.timeSlot, required this.pax, required this.tableId, required this.tableLabel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final menuAsync = ref.watch(_menuProvider(restaurantId));
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.preOrder),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
        actions: [
          if (cart.isNotEmpty)
            Badge(
              label: Text('${cartNotifier.totalItems}'),
              child: IconButton(icon: const Icon(Icons.shopping_cart_rounded), onPressed: () => _showCart(context, ref)),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: AppSizes.sm),
            child: Text(l10n.preOrderSubtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceMuted)),
          ),
          Expanded(
            child: menuAsync.when(
              data: (grouped) {
                if (grouped.isEmpty) return Center(child: Text(l10n.noData));
                return ListView(
                  padding: const EdgeInsets.all(AppSizes.md),
                  children: grouped.entries.map((entry) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: Text(entry.key, style: Theme.of(context).textTheme.titleMedium),
                        ),
                        ...entry.value.map((item) => _MenuItemCard(item: item, onAdd: () {
                          cartNotifier.addItem(item);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.itemAdded), duration: const Duration(seconds: 1)));
                        })),
                        const SizedBox(height: 8),
                      ],
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.surfaceVariant, width: 0.5))),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goToSummary(context, ref),
                  child: Text(l10n.skipPreOrder),
                ),
              ),
              if (cart.isNotEmpty) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _goToSummary(context, ref),
                    child: Text('${l10n.next} (${CurrencyFormatter.formatRupiah(cartNotifier.totalAmount)})'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _goToSummary(BuildContext context, WidgetRef ref) {
    context.push('/booking/summary', extra: {
      'restaurantId': restaurantId,
      'restaurantName': '', // Will be fetched in summary
      'date': date,
      'timeSlot': timeSlot,
      'pax': pax,
      'tableId': tableId,
      'tableLabel': tableLabel,
    });
  }

  void _showCart(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl))),
      builder: (context) {
        return Consumer(builder: (context, ref, _) {
          final cart = ref.watch(cartProvider);
          final notifier = ref.read(cartProvider.notifier);
          return Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(l10n.cart, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              if (cart.isEmpty)
                Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.cartEmpty, style: TextStyle(color: AppColors.onSurfaceMuted))))
              else
                ...cart.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(children: [
                    Expanded(child: Text(item.menuItem.name, style: Theme.of(context).textTheme.bodyMedium)),
                    Row(children: [
                      IconButton(icon: const Icon(Icons.remove_circle_outline, size: 20), onPressed: () => notifier.updateQuantity(item.menuItem.id, item.qty - 1)),
                      Text('${item.qty}', style: Theme.of(context).textTheme.titleSmall),
                      IconButton(icon: const Icon(Icons.add_circle_outline, size: 20), onPressed: () => notifier.updateQuantity(item.menuItem.id, item.qty + 1)),
                    ]),
                    SizedBox(width: 80, child: Text(CurrencyFormatter.formatRupiah(item.totalPrice), textAlign: TextAlign.right, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.primary))),
                  ]),
                )),
              if (cart.isNotEmpty) ...[
                const Divider(),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(l10n.total, style: Theme.of(context).textTheme.titleMedium),
                  Text(CurrencyFormatter.formatRupiah(notifier.totalAmount), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary)),
                ]),
              ],
              const SizedBox(height: 16),
            ]),
          );
        });
      },
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final VoidCallback onAdd;
  const _MenuItemCard({required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          child: SizedBox(
            width: 70, height: 70,
            child: item.imageUrl != null
                ? CachedNetworkImage(imageUrl: item.imageUrl!, fit: BoxFit.cover, errorWidget: (_, __, ___) => Container(color: AppColors.surfaceVariant, child: const Icon(Icons.fastfood, color: AppColors.onSurfaceMuted)))
                : Container(color: AppColors.surfaceVariant, child: const Icon(Icons.fastfood, color: AppColors.onSurfaceMuted)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name, style: Theme.of(context).textTheme.titleSmall),
          if (item.description.isNotEmpty) Text(item.description, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(CurrencyFormatter.formatRupiah(item.price), style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14)),
        ])),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onAdd,
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ]),
    );
  }
}
