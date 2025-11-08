import 'package:invoice_generator_app/features/invoice/domain/entities/invoice_item.dart';

class InvoiceItemModel extends InvoiceItem {
  const InvoiceItemModel({
    required super.id,
    required super.description,
    required super.quantity,
    required super.rate,
    super.discountPercentage,
  });

  factory InvoiceItemModel.fromEntity(InvoiceItem item) {
    return InvoiceItemModel(
      id: item.id,
      description: item.description,
      quantity: item.quantity,
      rate: item.rate,
      discountPercentage: item.discountPercentage,
    );
  }

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'] as String,
      description: json['description'] as String,
      quantity: json['quantity'] as int,
      rate: (json['rate'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'quantity': quantity,
      'rate': rate,
      'discountPercentage': discountPercentage,
    };
  }

  InvoiceItem toEntity() {
    return InvoiceItem(
      id: id,
      description: description,
      quantity: quantity,
      rate: rate,
      discountPercentage: discountPercentage,
    );
  }
}
