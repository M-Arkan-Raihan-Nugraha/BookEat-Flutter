import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/table_model.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../data/repositories/restaurant_repository.dart';

class TableManagementPage extends ConsumerWidget {
  final String restaurantId;
  const TableManagementPage({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tablesAsync = ref.watch(tablesProvider(restaurantId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.manageTables)),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddTableDialog(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: tablesAsync.when(
        data: (tables) {
          if (tables.isEmpty) return Center(child: Text(l10n.noData, style: TextStyle(color: AppColors.onSurfaceMuted)));
          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.lg),
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final t = tables[index];
              Color zoneColor;
              switch (t.zone) {
                case 'outdoor': zoneColor = AppColors.success; break;
                case 'vip': zoneColor = AppColors.warning; break;
                default: zoneColor = Colors.blue;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                child: Row(children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: zoneColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text(t.label, style: TextStyle(color: zoneColor, fontWeight: FontWeight.w700))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${l10n.table} ${t.label}', style: Theme.of(context).textTheme.titleSmall),
                    Text('${l10n.capacity(t.capacity)} • ${t.zone.toUpperCase()}', style: TextStyle(color: AppColors.onSurfaceMuted, fontSize: 12)),
                  ])),
                  IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20), onPressed: () async {
                    await RestaurantRepository().deleteTable(restaurantId, t.id);
                    ref.invalidate(tablesProvider(restaurantId));
                  }),
                ]),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showAddTableDialog(BuildContext context, WidgetRef ref) {
    final labelC = TextEditingController();
    final capacityC = TextEditingController(text: '4');
    String zone = 'indoor';
    final l10n = AppLocalizations.of(context)!;

    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.addTable),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: labelC, decoration: InputDecoration(labelText: l10n.tableLabel), style: const TextStyle(color: AppColors.onSurface)),
        const SizedBox(height: 12),
        TextField(controller: capacityC, decoration: InputDecoration(labelText: l10n.tableCapacity), keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.onSurface)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: zone,
          dropdownColor: AppColors.surfaceVariant,
          decoration: InputDecoration(labelText: l10n.tableZone),
          items: ['indoor', 'outdoor', 'vip'].map((z) => DropdownMenuItem(value: z, child: Text(z.toUpperCase()))).toList(),
          onChanged: (v) => setDialogState(() => zone = v!),
        ),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
        ElevatedButton(onPressed: () async {
          if (labelC.text.isNotEmpty) {
            await RestaurantRepository().createTable(TableModel(
              id: '', restaurantId: restaurantId, label: labelC.text, capacity: int.tryParse(capacityC.text) ?? 4, zone: zone,
              xPos: 10 + (DateTime.now().millisecond % 60).toDouble(), yPos: 10 + (DateTime.now().second % 60).toDouble(),
            ));
            ref.invalidate(tablesProvider(restaurantId));
            if (ctx.mounted) Navigator.pop(ctx);
          }
        }, child: Text(l10n.save)),
      ],
    )));
  }
}
