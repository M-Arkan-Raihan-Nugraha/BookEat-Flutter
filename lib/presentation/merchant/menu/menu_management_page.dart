import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/repositories/menu_repository.dart';

final _categoriesProvider = FutureProvider.family((ref, String restaurantId) => MenuRepository().getCategories(restaurantId));
final _menuItemsProvider = FutureProvider.family((ref, String restaurantId) => MenuRepository().getMenuItems(restaurantId));

class MenuManagementPage extends ConsumerStatefulWidget {
  final String restaurantId;
  const MenuManagementPage({super.key, required this.restaurantId});

  @override
  ConsumerState<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends ConsumerState<MenuManagementPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(_categoriesProvider(widget.restaurantId));
    final itemsAsync = ref.watch(_menuItemsProvider(widget.restaurantId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.manageMenu)),
      body: categoriesAsync.when(
        data: (categories) => itemsAsync.when(
          data: (items) {
            return ListView(
              padding: const EdgeInsets.all(AppSizes.lg),
              children: [
                // Add category button
                OutlinedButton.icon(
                  onPressed: () => _showCategoryDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addCategory),
                ),
                const SizedBox(height: 16),

                ...categories.map((cat) {
                  final catItems = items.where((i) => i.categoryId == cat.id).toList();
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(cat.name, style: Theme.of(context).textTheme.titleMedium),
                      IconButton(icon: const Icon(Icons.add_circle_outline, color: AppColors.primary), onPressed: () => _showMenuItemDialog(context, cat.id)),
                    ]),
                    ...catItems.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.name, style: Theme.of(context).textTheme.titleSmall),
                          Text(CurrencyFormatter.formatRupiah(item.price), style: TextStyle(color: AppColors.primary, fontSize: 13)),
                        ])),
                        Switch(
                          value: item.isAvailable,
                          activeTrackColor: AppColors.primary,
                          onChanged: (val) async {
                            final updated = MenuItemModel(id: item.id, categoryId: item.categoryId, restaurantId: item.restaurantId, name: item.name, description: item.description, price: item.price, imageUrl: item.imageUrl, isAvailable: val);
                            await MenuRepository().updateMenuItem(updated);
                            ref.invalidate(_menuItemsProvider(widget.restaurantId));
                          },
                        ),
                        IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20), onPressed: () async {
                          await MenuRepository().deleteMenuItem(widget.restaurantId, item.id);
                          ref.invalidate(_menuItemsProvider(widget.restaurantId));
                        }),
                      ]),
                    )),
                    const SizedBox(height: 16),
                  ]);
                }),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context) {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.addCategory),
      content: TextField(controller: controller, decoration: InputDecoration(labelText: l10n.categoryName), style: const TextStyle(color: AppColors.onSurface)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
        ElevatedButton(onPressed: () async {
          if (controller.text.isNotEmpty) {
            await MenuRepository().createCategory(MenuCategoryModel(id: '', restaurantId: widget.restaurantId, name: controller.text));
            ref.invalidate(_categoriesProvider(widget.restaurantId));
            if (ctx.mounted) Navigator.pop(ctx);
          }
        }, child: Text(l10n.save)),
      ],
    ));
  }

  void _showMenuItemDialog(BuildContext context, String categoryId) {
    final nameC = TextEditingController();
    final descC = TextEditingController();
    final priceC = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.addMenuItem),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameC, decoration: InputDecoration(labelText: l10n.itemName), style: const TextStyle(color: AppColors.onSurface)),
        const SizedBox(height: 12),
        TextField(controller: descC, decoration: InputDecoration(labelText: l10n.itemDescription), style: const TextStyle(color: AppColors.onSurface)),
        const SizedBox(height: 12),
        TextField(controller: priceC, decoration: InputDecoration(labelText: l10n.itemPrice), keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.onSurface)),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
        ElevatedButton(onPressed: () async {
          if (nameC.text.isNotEmpty && priceC.text.isNotEmpty) {
            await MenuRepository().createMenuItem(MenuItemModel(id: '', categoryId: categoryId, restaurantId: widget.restaurantId, name: nameC.text, description: descC.text, price: double.tryParse(priceC.text) ?? 0));
            ref.invalidate(_menuItemsProvider(widget.restaurantId));
            if (ctx.mounted) Navigator.pop(ctx);
          }
        }, child: Text(l10n.save)),
      ],
    ));
  }
}
