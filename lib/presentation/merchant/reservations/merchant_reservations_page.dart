import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/reservation_provider.dart';

class MerchantReservationsPage extends ConsumerWidget {
  final String restaurantId;
  const MerchantReservationsPage({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final reservationsAsync = ref.watch(merchantReservationsProvider(restaurantId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.manageReservations)),
      body: reservationsAsync.when(
        data: (reservations) {
          if (reservations.isEmpty) return Center(child: Text(l10n.noData, style: TextStyle(color: AppColors.onSurfaceMuted)));
          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.lg),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final r = reservations[index];
              Color statusColor;
              switch (r.status) {
                case 'confirmed': statusColor = AppColors.success; break;
                case 'pending': statusColor = AppColors.warning; break;
                case 'seated': statusColor = Colors.blue; break;
                default: statusColor = AppColors.onSurfaceMuted;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(r.customerName ?? 'Customer', style: Theme.of(context).textTheme.titleMedium),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppSizes.radiusFull)),
                      child: Text(r.status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text('${DateFormatter.formatDate(r.date)} • ${r.timeSlot} • ${l10n.table} ${r.tableLabel ?? '-'} • ${r.pax} ${l10n.guests}',
                    style: TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13)),
                  if (r.isActive) ...[
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, children: [
                      if (r.isPending) ...[
                        _ActionChip(label: l10n.approve, color: AppColors.success, onTap: () {
                          ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'confirmed');
                          ref.invalidate(merchantReservationsProvider(restaurantId));
                        }),
                        _ActionChip(label: l10n.reject, color: AppColors.error, onTap: () {
                          ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'cancelled');
                          ref.invalidate(merchantReservationsProvider(restaurantId));
                        }),
                      ],
                      if (r.isConfirmed) _ActionChip(label: l10n.markSeated, color: Colors.blue, onTap: () {
                        ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'seated');
                        ref.invalidate(merchantReservationsProvider(restaurantId));
                      }),
                      if (r.isSeated) _ActionChip(label: l10n.markCompleted, color: AppColors.success, onTap: () {
                        ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'completed');
                        ref.invalidate(merchantReservationsProvider(restaurantId));
                      }),
                      if (r.isConfirmed || r.isPending) _ActionChip(label: l10n.markNoShow, color: AppColors.onSurfaceMuted, onTap: () {
                        ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'no_show');
                        ref.invalidate(merchantReservationsProvider(restaurantId));
                      }),
                    ]),
                  ],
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
}

class _ActionChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppSizes.radiusFull), border: Border.all(color: color.withValues(alpha: 0.3))),
        child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
