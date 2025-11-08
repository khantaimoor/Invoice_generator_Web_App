import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:invoice_generator_app/features/invoice/data/models/invoice_model.dart';

abstract class InvoiceLocalDataSource {
  Future<void> cacheInvoice(InvoiceModel invoice);
  Future<List<InvoiceModel>> getCachedInvoices();
  Future<InvoiceModel?> getCachedInvoiceById(String id);
  Future<void> deleteCachedInvoice(String id);
}

class InvoiceLocalDataSourceImpl implements InvoiceLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String cachedInvoicesKey = 'CACHED_INVOICES';

  InvoiceLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> cacheInvoice(InvoiceModel invoice) async {
    final invoices = await getCachedInvoices();

    // Remove existing invoice with same id if exists
    invoices.removeWhere((inv) => inv.id == invoice.id);

    // Add new/updated invoice
    invoices.add(invoice);

    // Save to shared preferences
    final jsonString = json.encode(
      invoices.map((inv) => inv.toJson()).toList(),
    );

    await sharedPreferences.setString(cachedInvoicesKey, jsonString);
  }

  @override
  Future<List<InvoiceModel>> getCachedInvoices() async {
    final jsonString = sharedPreferences.getString(cachedInvoicesKey);

    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((json) => InvoiceModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  @override
  Future<InvoiceModel?> getCachedInvoiceById(String id) async {
    final invoices = await getCachedInvoices();
    try {
      return invoices.firstWhere((invoice) => invoice.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteCachedInvoice(String id) async {
    final invoices = await getCachedInvoices();
    invoices.removeWhere((invoice) => invoice.id == id);

    final jsonString = json.encode(
      invoices.map((inv) => inv.toJson()).toList(),
    );

    await sharedPreferences.setString(cachedInvoicesKey, jsonString);
  }
}
