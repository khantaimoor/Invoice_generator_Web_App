import 'package:equatable/equatable.dart';

class InvoiceItem extends Equatable {
  final String id;
  final String description;
  final int quantity;
  final double rate;
  final double discountPercentage;

  const InvoiceItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.rate,
    this.discountPercentage = 0.0,
  });

  double get subtotal => quantity * rate;

  double get discountAmount => subtotal * (discountPercentage / 100);

  double get total => subtotal - discountAmount;

  InvoiceItem copyWith({
    String? id,
    String? description,
    int? quantity,
    double? rate,
    double? discountPercentage,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      discountPercentage: discountPercentage ?? this.discountPercentage,
    );
  }

  @override
  List<Object?> get props =>
      [id, description, quantity, rate, discountPercentage];
}
