import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class MayarService {
  static const String _baseUrl = 'https://api.mayar.id/hl/v1';

  static String get _apiKey {
    final key = dotenv.env['MAYAR_API_KEY'] ?? '';
    assert(key.isNotEmpty, '❌ MAYAR_API_KEY tidak ditemukan di .env');
    return key;
  }

  /// Create an invoice/payment link via Mayar.id Headless API
  static Future<MayarInvoiceResult> createInvoice({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String description,
    required double amount,
    required String redirectUrl,
    String? orderId,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/invoice/create'),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': customerName,
        'email': customerEmail,
        'mobile': customerPhone,
        'description': description,
        'redirectUrl': redirectUrl,
        'items': [
          {
            'quantity': 1,
            'rate': amount.toInt(),
            'description': description,
          },
        ],
        'extraData': {
          'orderId': orderId ?? '',
        },
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final result = data['data'] as Map<String, dynamic>?;

      return MayarInvoiceResult(
        invoiceId: result?['id']?.toString() ?? '',
        checkoutUrl: result?['link']?.toString() ?? '',
        success: true,
      );
    } else {
      return MayarInvoiceResult(
        invoiceId: '',
        checkoutUrl: '',
        success: false,
        error: 'Gagal membuat invoice: ${response.statusCode}',
      );
    }
  }

  /// Check invoice/payment status
  static Future<String> checkPaymentStatus(String invoiceId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/invoice/$invoiceId'),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']?['status']?.toString() ?? 'unknown';
    }
    return 'unknown';
  }
}

class MayarInvoiceResult {
  final String invoiceId;
  final String checkoutUrl;
  final bool success;
  final String? error;

  const MayarInvoiceResult({
    required this.invoiceId,
    required this.checkoutUrl,
    required this.success,
    this.error,
  });
}
