import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/table_model.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../providers/reservation_provider.dart';

class TableSelectionPage extends ConsumerStatefulWidget {
  final String restaurantId;
  final String date;
  final String timeSlot;
  final int pax;

  const TableSelectionPage({
    super.key,
    required this.restaurantId,
    required this.date,
    required this.timeSlot,
    required this.pax,
  });

  @override
  ConsumerState<TableSelectionPage> createState() => _TableSelectionPageState();
}

class _TableSelectionPageState extends ConsumerState<TableSelectionPage> {
  String? _selectedTableId;
  String? _selectedTableLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tablesAsync = ref.watch(tablesProvider(widget.restaurantId));
    final bookedAsync = ref.watch(bookedTableIdsProvider((
      restaurantId: widget.restaurantId,
      date: widget.date,
      timeSlot: widget.timeSlot,
    )));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.selectTable),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: AppSizes.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legend(AppColors.tableAvailable, l10n.available),
                const SizedBox(width: 20),
                _legend(AppColors.tableBooked, l10n.booked),
                const SizedBox(width: 20),
                _legend(AppColors.tableSelected, l10n.selected),
              ],
            ),
          ),
          Expanded(
            child: tablesAsync.when(
              data: (tables) => bookedAsync.when(
                data: (bookedIds) => _buildMap(tables, bookedIds),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
          if (_selectedTableId != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.table_restaurant_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(l10n.tableInfo(_selectedTableLabel ?? ''),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary)),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.surfaceVariant, width: 0.5)),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _selectedTableId != null
                ? () => context.push('/booking/preorder/${widget.restaurantId}', extra: {
                      'date': widget.date,
                      'timeSlot': widget.timeSlot,
                      'pax': widget.pax,
                      'tableId': _selectedTableId!,
                      'tableLabel': _selectedTableLabel!,
                    })
                : null,
            child: Text(l10n.next),
          ),
        ),
      ),
    );
  }

  Widget _buildMap(List<TableModel> tables, List<String> bookedIds) {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 3.0,
      child: Container(
        margin: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          return Stack(
            children: [
              CustomPaint(size: Size(constraints.maxWidth, constraints.maxHeight), painter: _GridPainter()),
              ...tables.map((table) {
                final isBooked = bookedIds.contains(table.id);
                final isSelected = _selectedTableId == table.id;
                final canSelect = !isBooked && table.capacity >= widget.pax;
                Color color = isSelected ? AppColors.tableSelected : isBooked ? AppColors.tableBooked : !canSelect ? AppColors.tableDisabled : AppColors.tableAvailable;
                final size = 44.0 + (table.capacity * 4.0);
                return Positioned(
                  left: table.xPos * constraints.maxWidth / 100,
                  top: table.yPos * constraints.maxHeight / 100,
                  child: GestureDetector(
                    onTap: canSelect ? () => setState(() { _selectedTableId = table.id; _selectedTableLabel = table.label; }) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: table.capacity <= 4 ? size : size * 1.4,
                      height: size,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        border: Border.all(color: color, width: 2),
                        borderRadius: BorderRadius.circular(table.capacity <= 4 ? AppSizes.radiusFull : AppSizes.radiusMd),
                        boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12, spreadRadius: 2)] : null,
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(table.label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
                        Text('${table.capacity}p', style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 10)),
                      ]),
                    ),
                  ),
                );
              }),
            ],
          );
        }),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceMuted)),
    ]);
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.surfaceVariant.withValues(alpha: 0.3)..strokeWidth = 0.5;
    for (var i = 0.0; i < size.width; i += 40) { canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint); }
    for (var i = 0.0; i < size.height; i += 40) { canvas.drawLine(Offset(0, i), Offset(size.width, i), paint); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
