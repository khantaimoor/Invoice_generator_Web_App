import 'package:equatable/equatable.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/business.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/client.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice_item.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/bank_details.dart';

class Invoice extends Equatable {
  final String id;
  final String invoiceNumber;
  final String? logoPath;
  final DateTime issueDate;
  final DateTime dueDate;
  final String currency;
  final Business business;
  final Client client;
  final List<InvoiceItem> items;
  final double shippingCost;
  final String paymentMethod;
  final BankDetails? bankDetails;
  final String notes;
  final String termsAndConditions;
  final DateTime createdAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    this.logoPath,
    required this.issueDate,
    required this.dueDate,
    required this.currency,
    required this.business,
    required this.client,
    required this.items,
    this.shippingCost = 0.0,
    required this.paymentMethod,
    this.bankDetails,
    this.notes = '',
    this.termsAndConditions = '',
    required this.createdAt,
  });

  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.total);
  }

  double get totalAmount {
    return subtotal + shippingCost;
  }

  Invoice copyWith({
    String? id,
    String? invoiceNumber,
    String? logoPath,
    DateTime? issueDate,
    DateTime? dueDate,
    String? currency,
    Business? business,
    Client? client,
    List<InvoiceItem>? items,
    double? shippingCost,
    String? paymentMethod,
    BankDetails? bankDetails,
    String? notes,
    String? termsAndConditions,
    DateTime? createdAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      logoPath: logoPath ?? this.logoPath,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      currency: currency ?? this.currency,
      business: business ?? this.business,
      client: client ?? this.client,
      items: items ?? this.items,
      shippingCost: shippingCost ?? this.shippingCost,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      bankDetails: bankDetails ?? this.bankDetails,
      notes: notes ?? this.notes,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        logoPath,
        issueDate,
        dueDate,
        currency,
        business,
        client,
        items,
        shippingCost,
        paymentMethod,
        bankDetails,
        notes,
        termsAndConditions,
        createdAt,
      ];
}
