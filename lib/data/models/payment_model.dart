class PaymentModel {
  final String id;
  final String reservationId;
  final String method;
  final double amount;
  final String status; // pending, paid, failed, refunded
  final String? mayarInvoiceId;
  final String? checkoutUrl;
  final DateTime? paidAt;
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    required this.reservationId,
    required this.method,
    required this.amount,
    required this.status,
    this.mayarInvoiceId,
    this.checkoutUrl,
    this.paidAt,
    required this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String,
      reservationId: json['reservation_id'] as String,
      method: json['method'] as String? ?? 'mayar',
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      mayarInvoiceId: json['mayar_invoice_id'] as String?,
      checkoutUrl: json['checkout_url'] as String?,
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'reservation_id': reservationId,
      'method': method,
      'amount': amount,
      'status': status,
      'mayar_invoice_id': mayarInvoiceId,
      'checkout_url': checkoutUrl,
    };
  }

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
}
