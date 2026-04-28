import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/reservation_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/reservation_provider.dart';

class BookingSummaryPage extends ConsumerStatefulWidget {
  final String restaurantId, restaurantName, date, timeSlot, tableId, tableLabel;
  final int pax;

  const BookingSummaryPage({super.key, required this.restaurantId, required this.restaurantName, required this.date, required this.timeSlot, required this.pax, required this.tableId, required this.tableLabel});

  @override
  ConsumerState<BookingSummaryPage> createState() => _BookingSummaryPageState();
}

class _BookingSummaryPageState extends ConsumerState<BookingSummaryPage> {
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmBooking() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authStateProvider).user!;
      final cartItems = ref.read(cartProvider);
      final cartNotifier = ref.read(cartProvider.notifier);
      final reservationRepo = ref.read(reservationRepositoryProvider);

      final totalAmount = cartNotifier.totalAmount;

      final reservation = await reservationRepo.createReservation(ReservationModel(
        id: '',
        customerId: user.id,
        restaurantId: widget.restaurantId,
        tableId: widget.tableId,
        date: DateTime.parse(widget.date),
        timeSlot: widget.timeSlot,
        pax: widget.pax,
        status: 'pending',
        totalAmount: totalAmount,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        createdAt: DateTime.now(),
      ));

      // Insert pre-order items
      if (cartItems.isNotEmpty) {
        final items = cartItems.map((c) => ReservationItemModel(
          id: '', reservationId: reservation.id, menuItemId: c.menuItem.id, qty: c.qty, priceAtOrder: c.menuItem.price,
        )).toList();
        await reservationRepo.insertReservationItems(items);
      }

      cartNotifier.clearCart();

      if (!mounted) return;
      if (totalAmount > 0) {
        context.go('/payment/${reservation.id}');
      } else {
        _showSuccessDialog();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        icon: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 64),
        title: Text(l10n.bookingConfirmed),
        content: Text(l10n.bookingConfirmedMsg),
        actions: [ElevatedButton(onPressed: () { Navigator.of(ctx).pop(); context.go('/home'); }, child: Text(l10n.backToHome))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final totalAmount = cartNotifier.totalAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.bookingSummary), leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Glassmorphism summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusXl),
              border: Border.all(color: AppColors.surfaceVariant),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _infoRow(Icons.restaurant_rounded, l10n.restaurant, widget.restaurantName.isNotEmpty ? widget.restaurantName : 'Restaurant'),
              const Divider(height: 24),
              _infoRow(Icons.calendar_today_rounded, l10n.date, DateFormatter.formatDate(DateTime.parse(widget.date))),
              const SizedBox(height: 12),
              _infoRow(Icons.access_time_rounded, l10n.time, widget.timeSlot),
              const SizedBox(height: 12),
              _infoRow(Icons.table_restaurant_rounded, l10n.table, widget.tableLabel),
              const SizedBox(height: 12),
              _infoRow(Icons.people_rounded, l10n.guestCount, '${widget.pax}'),
            ]),
          ),
          const SizedBox(height: 20),

          // Pre-order items
          if (cart.isNotEmpty) ...[
            Text(l10n.preOrderItems, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...cart.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Text('${item.menuItem.name} x${item.qty}', style: Theme.of(context).textTheme.bodyMedium)),
                Text(CurrencyFormatter.formatRupiah(item.totalPrice), style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ]),
            )),
            const Divider(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(l10n.total, style: Theme.of(context).textTheme.titleMedium),
              Text(CurrencyFormatter.formatRupiah(totalAmount), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.primary)),
            ]),
            const SizedBox(height: 20),
          ],

          // Notes
          Text(l10n.notes, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(controller: _notesController, maxLines: 3, style: const TextStyle(color: AppColors.onSurface), decoration: InputDecoration(hintText: l10n.notesHint)),
          const SizedBox(height: 80),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.surfaceVariant, width: 0.5))),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _confirmBooking,
            child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(l10n.confirmBooking),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 20, color: AppColors.primary),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13)),
      const Spacer(),
      Text(value, style: Theme.of(context).textTheme.titleSmall),
    ]);
  }
}
