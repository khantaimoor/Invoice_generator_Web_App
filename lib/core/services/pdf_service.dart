import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/core/utils/formatters.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
// Conditional import for web
import 'pdf_service_web.dart' if (dart.library.io) 'pdf_service_mobile.dart'
    as platform;

class PdfService {
  // Generate PDF and save/download based on platform
  static Future<String> generateAndSaveInvoicePdf(Invoice invoice,
      {Uint8List? logoBytes}) async {
    final pdfBytes = await _generatePdfBytes(invoice, logoBytes);

    if (kIsWeb) {
      // Web: Download PDF directly
      _downloadPdfWeb(pdfBytes, 'invoice_${invoice.invoiceNumber}.pdf');

      // Save invoice metadata to local storage
      await _saveInvoiceMetadata(invoice);

      return 'Invoice downloaded successfully!';
    } else {
      // Mobile: Save to file system
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfBytes);

      // Save invoice metadata
      await _saveInvoiceMetadata(invoice);

      return file.path;
    }
  }

  // Generate PDF bytes
  static Future<Uint8List> _generatePdfBytes(
      Invoice invoice, Uint8List? logoBytes) async {
    final pdf = pw.Document();

    // Load logo if available
    pw.ImageProvider? logo;
    if (logoBytes != null) {
      logo = pw.MemoryImage(logoBytes);
    } else if (invoice.logoPath != null && !kIsWeb) {
      try {
        final logoFile = File(invoice.logoPath!);
        final bytes = await logoFile.readAsBytes();
        logo = pw.MemoryImage(bytes);
      } catch (e) {
        // Logo loading failed, continue without it
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header Section
          _buildHeader(invoice, logo),
          pw.SizedBox(height: 30),

          // Invoice Info
          _buildInvoiceInfo(invoice),
          pw.SizedBox(height: 30),

          // Business and Client Details
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _buildBusinessDetails(invoice),
              ),
              pw.SizedBox(width: 20),
              pw.Expanded(
                child: _buildClientDetails(invoice),
              ),
            ],
          ),
          pw.SizedBox(height: 30),

          // Items Table
          _buildItemsTable(invoice),
          pw.SizedBox(height: 20),

          // Totals
          _buildTotals(invoice),
          pw.SizedBox(height: 30),

          // Payment Details
          if (invoice.paymentMethod.isNotEmpty) ...[
            _buildPaymentDetails(invoice),
            pw.SizedBox(height: 20),
          ],

          // Notes and Terms
          if (invoice.notes.isNotEmpty ||
              invoice.termsAndConditions.isNotEmpty) ...[
            _buildNotesAndTerms(invoice),
          ],

          // Footer
          pw.Spacer(),
          _buildFooter(),
        ],
      ),
    );

    return pdf.save();
  }

  // Download PDF for web platform
  static void _downloadPdfWeb(Uint8List bytes, String filename) {
    if (kIsWeb) {
      platform.downloadPdfWeb(bytes, filename);
    }
  }

  // Save invoice metadata to SharedPreferences
  static Future<void> _saveInvoiceMetadata(Invoice invoice) async {
    final prefs = await SharedPreferences.getInstance();
    final invoices = await getSavedInvoices();

    final invoiceJson = {
      'invoiceNumber': invoice.invoiceNumber,
      'businessName': invoice.business.name,
      'clientName': invoice.client.name,
      'issueDate': invoice.issueDate.toIso8601String(),
      'dueDate': invoice.dueDate.toIso8601String(),
      'total': invoice.totalAmount,
      'currency': invoice.currency,
      'savedAt': DateTime.now().toIso8601String(),
    };

    invoices.add(invoiceJson);
    await prefs.setString('saved_invoices', jsonEncode(invoices));
  }

  // Get saved invoices metadata
  static Future<List<Map<String, dynamic>>> getSavedInvoices() async {
    final prefs = await SharedPreferences.getInstance();
    final invoicesJson = prefs.getString('saved_invoices');

    if (invoicesJson == null) return [];

    final List<dynamic> decoded = jsonDecode(invoicesJson);
    return decoded.cast<Map<String, dynamic>>();
  }

  // Delete invoice metadata
  static Future<void> deleteInvoice(String invoiceNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final invoices = await getSavedInvoices();

    invoices.removeWhere((inv) => inv['invoiceNumber'] == invoiceNumber);
    await prefs.setString('saved_invoices', jsonEncode(invoices));
  }

  // Legacy method for backward compatibility
  static Future<File> generateInvoicePdf(Invoice invoice) async {
    if (kIsWeb) {
      throw UnsupportedError('Use generateAndSaveInvoicePdf for web platform');
    }

    final pdfBytes = await _generatePdfBytes(invoice, null);
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(pdfBytes);

    return file;
  }

  static pw.Widget _buildHeader(Invoice invoice, pw.ImageProvider? logo) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (logo != null)
          pw.Container(
            width: 100,
            height: 100,
            child: pw.Image(logo, fit: pw.BoxFit.contain),
          )
        else
          pw.Container(
            width: 100,
            height: 100,
            decoration: pw.BoxDecoration(
              color: PdfColors.indigo,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Center(
              child: pw.Text(
                'LOGO',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'INVOICE',
              style: pw.TextStyle(
                fontSize: 36,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.indigo,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              invoice.invoiceNumber,
              style: pw.TextStyle(
                fontSize: 16,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildInvoiceInfo(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey200,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoItem(
            'Issue Date',
            DateFormatter.formatDate(invoice.issueDate),
          ),
          _buildInfoItem(
            'Due Date',
            DateFormatter.formatDate(invoice.dueDate),
          ),
          _buildInfoItem(
            'Currency',
            invoice.currency.split(' ')[0],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildBusinessDetails(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'FROM',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            invoice.business.name,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            invoice.business.address,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Phone: ${invoice.business.phone}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Email: ${invoice.business.email}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          if (invoice.business.taxId.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Tax ID: ${invoice.business.taxId}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildClientDetails(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'BILL TO',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            invoice.client.name,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            invoice.client.address,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Phone: ${invoice.client.phone}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Email: ${invoice.client.email}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          if (invoice.client.taxId.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Tax ID: ${invoice.client.taxId}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(Invoice invoice) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(
            color: PdfColors.indigo,
          ),
          children: [
            _buildTableCell('Description', isHeader: true),
            _buildTableCell('Qty', isHeader: true),
            _buildTableCell('Rate', isHeader: true),
            _buildTableCell('Discount', isHeader: true),
            _buildTableCell('Amount', isHeader: true),
          ],
        ),
        // Items
        ...invoice.items.map((item) {
          return pw.TableRow(
            children: [
              _buildTableCell(item.description),
              _buildTableCell('${item.quantity}'),
              _buildTableCell(
                CurrencyFormatter.formatAmount(item.rate, invoice.currency),
              ),
              _buildTableCell('${item.discountPercentage}%'),
              _buildTableCell(
                CurrencyFormatter.formatAmount(item.total, invoice.currency),
              ),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 11 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
        ),
      ),
    );
  }

  static pw.Widget _buildTotals(Invoice invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 250,
          child: pw.Column(
            children: [
              _buildTotalRow(
                'Subtotal',
                CurrencyFormatter.formatAmount(
                    invoice.subtotal, invoice.currency),
              ),
              pw.SizedBox(height: 8),
              _buildTotalRow(
                'Shipping',
                CurrencyFormatter.formatAmount(
                    invoice.shippingCost, invoice.currency),
              ),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              _buildTotalRow(
                'Total Amount',
                CurrencyFormatter.formatAmount(
                    invoice.totalAmount, invoice.currency),
                isBold: true,
                color: PdfColors.indigo,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTotalRow(
    String label,
    String amount, {
    bool isBold = false,
    PdfColor? color,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color,
          ),
        ),
        pw.Text(
          amount,
          style: pw.TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPaymentDetails(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PAYMENT METHOD',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            invoice.paymentMethod,
            style: const pw.TextStyle(fontSize: 11),
          ),
          if (invoice.bankDetails != null) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'BANK DETAILS',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Bank: ${invoice.bankDetails!.bankName}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'Account Holder: ${invoice.bankDetails!.accountHolderName}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'Account Number: ${invoice.bankDetails!.accountNumber}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            if (invoice.bankDetails!.accountType.isNotEmpty)
              pw.Text(
                'Account Type: ${invoice.bankDetails!.accountType}',
                style: const pw.TextStyle(fontSize: 10),
              ),
            if (invoice.bankDetails!.iban.isNotEmpty)
              pw.Text(
                'IBAN: ${invoice.bankDetails!.iban}',
                style: const pw.TextStyle(fontSize: 10),
              ),
            if (invoice.bankDetails!.swiftCode.isNotEmpty)
              pw.Text(
                'SWIFT: ${invoice.bankDetails!.swiftCode}',
                style: const pw.TextStyle(fontSize: 10),
              ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildNotesAndTerms(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (invoice.notes.isNotEmpty) ...[
          pw.Text(
            'NOTES',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            invoice.notes,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 16),
        ],
        if (invoice.termsAndConditions.isNotEmpty) ...[
          pw.Text(
            'TERMS & CONDITIONS',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            invoice.termsAndConditions,
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 16),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey300),
        ),
      ),
      child: pw.Center(
        child: pw.Text(
          'Thank you for your business!',
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      ),
    );
  }

  /// Preview PDF in the app
  static Future<void> previewPdf(Invoice invoice) async {
    final pdf = pw.Document();

    // Load logo if available
    pw.ImageProvider? logo;
    if (invoice.logoPath != null) {
      try {
        final logoFile = File(invoice.logoPath!);
        final logoBytes = await logoFile.readAsBytes();
        logo = pw.MemoryImage(logoBytes);
      } catch (e) {
        // Error is silently handled to prevent app crashes
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _buildHeader(invoice, logo),
          pw.SizedBox(height: 30),
          _buildInvoiceInfo(invoice),
          pw.SizedBox(height: 30),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _buildBusinessDetails(invoice)),
              pw.SizedBox(width: 20),
              pw.Expanded(child: _buildClientDetails(invoice)),
            ],
          ),
          pw.SizedBox(height: 30),
          _buildItemsTable(invoice),
          pw.SizedBox(height: 20),
          _buildTotals(invoice),
          pw.SizedBox(height: 30),
          if (invoice.paymentMethod.isNotEmpty) ...[
            _buildPaymentDetails(invoice),
            pw.SizedBox(height: 20),
          ],
          if (invoice.notes.isNotEmpty ||
              invoice.termsAndConditions.isNotEmpty) ...[
            _buildNotesAndTerms(invoice),
          ],
          pw.Spacer(),
          _buildFooter(),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  /// Share PDF via system share dialog
  static Future<void> sharePdf(Invoice invoice) async {
    final file = await generateInvoicePdf(invoice);
    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: 'invoice_${invoice.invoiceNumber}.pdf',
    );
  }
}
