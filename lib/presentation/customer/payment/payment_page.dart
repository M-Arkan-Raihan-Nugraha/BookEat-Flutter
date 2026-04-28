import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/services/mayar_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/reservation_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../data/models/review_model.dart';

class PaymentPage extends ConsumerStatefulWidget {
  final String reservationId;
  const PaymentPage({super.key, required this.reservationId});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  bool _isLoading = true;
  String? _checkoutUrl;
  String? _error;
  WebViewController? _webController;

  @override
  void initState() {
    super.initState();
    _createPayment();
  }

  Future<void> _createPayment() async {
    // --- TEMPORARY: DISABLE PAYMENT GATEWAY FOR TESTING ---
    await Future.delayed(const Duration(seconds: 1)); // simulate loading
    if (mounted) {
      _handlePaymentSuccess();
    }
    return;
    // ------------------------------------------------------

    /*
    try {
      final user = ref.read(authStateProvider).user!;
      final result = await MayarService.createInvoice(
        customerName: user.name,
        customerEmail: user.email,
        customerPhone: user.phone,
        description: 'BookEat Reservation #${widget.reservationId.substring(0, 8)}',
        amount: 50000, // Will be dynamic based on reservation
        redirectUrl: 'https://bookeat.app/payment/success',
        orderId: widget.reservationId,
      );

      if (result.success) {
        setState(() { _checkoutUrl = result.checkoutUrl; _isLoading = false; });
        _webController = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(NavigationDelegate(
            onNavigationRequest: (request) {
              if (request.url.contains('payment/success')) {
                _handlePaymentSuccess();
                return NavigationDecision.prevent;
              }
              return NavigationDecision.navigate;
            },
          ))
          ..loadRequest(Uri.parse(_checkoutUrl!));
      } else {
        setState(() { _error = result.error; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
    */
  }

  void _handlePaymentSuccess() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(reservationRepositoryProvider);
    await repo.updateReservationStatus(widget.reservationId, 'confirmed');

    if (!mounted) return;
    
    final reservation = await repo.getReservation(widget.reservationId);
    if (!mounted) return;

    final ratingCtrl = TextEditingController();
    int selectedRating = 5;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(l10n.paymentSuccess),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.bookingConfirmedMsg),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(l10n.rateExperience, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setState(() => selectedRating = index + 1),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ratingCtrl,
                decoration: InputDecoration(
                  hintText: l10n.reviewHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.invalidate(customerReservationsProvider);
                context.go('/home');
              },
              child: const Text('Lewati'),
            ),
            ElevatedButton(
              onPressed: () async {
                final user = ref.read(authStateProvider).user;
                if (user != null) {
                  final reviewRepo = ref.read(restaurantRepositoryProvider);
                  final review = ReviewModel(
                    id: '',
                    reservationId: widget.reservationId,
                    restaurantId: reservation.restaurantId,
                    customerId: user.id,
                    customerName: user.name,
                    rating: selectedRating,
                    comment: ratingCtrl.text,
                    createdAt: DateTime.now(),
                  );
                  await reviewRepo.createReview(review);
                }
                if (!mounted) return;
                Navigator.of(context).pop();
                ref.invalidate(customerReservationsProvider);
                context.go('/home');
              },
              child: Text(l10n.submitReview),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.payment), leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop())),
      body: _isLoading
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              Text(l10n.paymentProcessing, style: TextStyle(color: AppColors.onSurfaceMuted)),
            ]))
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(AppSizes.lg), child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(l10n.paymentFailed, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: AppColors.onSurfaceMuted), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () { setState(() { _isLoading = true; _error = null; }); _createPayment(); }, child: Text(l10n.tryAgain)),
                ])))
              : _webController != null
                  ? WebViewWidget(controller: _webController!)
                  : const SizedBox(),
    );
  }
}
