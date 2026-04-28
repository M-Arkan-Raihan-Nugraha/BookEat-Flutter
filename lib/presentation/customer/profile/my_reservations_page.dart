import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/reservation_provider.dart';

class MyReservationsPage extends ConsumerWidget {
  const MyReservationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).user;
    if (user == null) return const SizedBox();

    final reservationsAsync = ref.watch(customerReservationsProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.myReservations)),
      body: reservationsAsync.when(
        data: (reservations) {
          if (reservations.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.calendar_today_outlined, size: 64, color: AppColors.onSurfaceMuted),
              const SizedBox(height: 16),
              Text(l10n.noData, style: TextStyle(color: AppColors.onSurfaceMuted, fontSize: 16)),
            ]));
          }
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
                case 'completed': statusColor = AppColors.onSurfaceMuted; break;
                default: statusColor = AppColors.error;
              }
              String statusText;
              switch (r.status) {
                case 'confirmed': statusText = l10n.confirmed; break;
                case 'pending': statusText = l10n.pending; break;
                case 'seated': statusText = l10n.seated; break;
                case 'completed': statusText = l10n.completed; break;
                case 'cancelled': statusText = l10n.cancelled; break;
                case 'no_show': statusText = l10n.noShow; break;
                default: statusText = r.status;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(r.restaurantName ?? 'Restaurant', style: Theme.of(context).textTheme.titleMedium)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppSizes.radiusFull)),
                      child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.onSurfaceMuted),
                    const SizedBox(width: 6),
                    Text(DateFormatter.formatDate(r.date), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 16),
                    Icon(Icons.access_time_outlined, size: 14, color: AppColors.onSurfaceMuted),
                    const SizedBox(width: 6),
                    Text(r.timeSlot, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.table_restaurant_outlined, size: 14, color: AppColors.onSurfaceMuted),
                    const SizedBox(width: 6),
                    Text(r.tableLabel ?? '-', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 16),
                    Icon(Icons.people_outlined, size: 14, color: AppColors.onSurfaceMuted),
                    const SizedBox(width: 6),
                    Text('${r.pax} ${l10n.guests}', style: Theme.of(context).textTheme.bodySmall),
                  ]),
                  if (r.totalAmount > 0) ...[
                    const SizedBox(height: 8),
                    Text(CurrencyFormatter.formatRupiah(r.totalAmount), style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                  if (r.isPending) ...[
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, child: OutlinedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: Text(l10n.cancelBooking),
                          content: Text(l10n.cancelConfirm),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.no)),
                            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.yes)),
                          ],
                        ));
                        if (confirm == true) {
                          await ref.read(reservationRepositoryProvider).updateReservationStatus(r.id, 'cancelled');
                          ref.invalidate(customerReservationsProvider(user.id));
                        }
                      },
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                      child: Text(l10n.cancelBooking),
                    )),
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
