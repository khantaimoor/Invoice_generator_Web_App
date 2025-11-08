import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/features/invoice/data/models/business_model.dart';
import 'package:invoice_generator_app/features/invoice/data/models/client_model.dart';
import 'package:invoice_generator_app/features/invoice/data/models/invoice_item_model.dart';
import 'package:invoice_generator_app/features/invoice/data/models/bank_details_model.dart';

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.id,
    required super.invoiceNumber,
    super.logoPath,
    required super.issueDate,
    required super.dueDate,
    required super.currency,
    required super.business,
    required super.client,
    required super.items,
    super.shippingCost,
    required super.paymentMethod,
    super.bankDetails,
    super.notes,
    super.termsAndConditions,
    required super.createdAt,
  });

  factory InvoiceModel.fromEntity(Invoice invoice) {
    return InvoiceModel(
      id: invoice.id,
      invoiceNumber: invoice.invoiceNumber,
      logoPath: invoice.logoPath,
      issueDate: invoice.issueDate,
      dueDate: invoice.dueDate,
      currency: invoice.currency,
      business: invoice.business,
      client: invoice.client,
      items: invoice.items,
      shippingCost: invoice.shippingCost,
      paymentMethod: invoice.paymentMethod,
      bankDetails: invoice.bankDetails,
      notes: invoice.notes,
      termsAndConditions: invoice.termsAndConditions,
      createdAt: invoice.createdAt,
    );
  }

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'] as String,
      invoiceNumber: json['invoiceNumber'] as String,
      logoPath: json['logoPath'] as String?,
      issueDate: DateTime.parse(json['issueDate'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      currency: json['currency'] as String,
      business:
          BusinessModel.fromJson(json['business'] as Map<String, dynamic>),
      client: ClientModel.fromJson(json['client'] as Map<String, dynamic>),
      items: (json['items'] as List)
          .map(
              (item) => InvoiceItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      shippingCost: (json['shippingCost'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String,
      bankDetails: json['bankDetails'] != null
          ? BankDetailsModel.fromJson(
              json['bankDetails'] as Map<String, dynamic>)
          : null,
      notes: json['notes'] as String? ?? '',
      termsAndConditions: json['termsAndConditions'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'logoPath': logoPath,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'currency': currency,
      'business': BusinessModel.fromEntity(business).toJson(),
      'client': ClientModel.fromEntity(client).toJson(),
      'items': items
          .map((item) => InvoiceItemModel.fromEntity(item).toJson())
          .toList(),
      'shippingCost': shippingCost,
      'paymentMethod': paymentMethod,
      'bankDetails': bankDetails != null
          ? BankDetailsModel.fromEntity(bankDetails!).toJson()
          : null,
      'notes': notes,
      'termsAndConditions': termsAndConditions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Invoice toEntity() {
    return Invoice(
      id: id,
      invoiceNumber: invoiceNumber,
      logoPath: logoPath,
      issueDate: issueDate,
      dueDate: dueDate,
      currency: currency,
      business: business,
      client: client,
      items: items,
      shippingCost: shippingCost,
      paymentMethod: paymentMethod,
      bankDetails: bankDetails,
      notes: notes,
      termsAndConditions: termsAndConditions,
      createdAt: createdAt,
    );
  }
}
