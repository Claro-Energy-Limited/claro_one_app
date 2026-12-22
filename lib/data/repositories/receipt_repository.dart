import 'dart:convert';

import 'package:http/http.dart' as http;

/// Records a material receipt with v2.
class ReceiptRepository {
  Future<void> recordReceipt(String siteId, int quantity) async {
    await http.post(
      Uri.parse('https://v2.example.com/v1/stock/record_site_receipt'),
      body: jsonEncode({'siteId': siteId, 'quantity': quantity}),
    );
  }
}
