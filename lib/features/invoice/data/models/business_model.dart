import 'package:invoice_generator_app/features/invoice/domain/entities/business.dart';

class BusinessModel extends Business {
  const BusinessModel({
    required super.name,
    required super.address,
    required super.phone,
    required super.email,
    required super.taxId,
  });

  factory BusinessModel.fromEntity(Business business) {
    return BusinessModel(
      name: business.name,
      address: business.address,
      phone: business.phone,
      email: business.email,
      taxId: business.taxId,
    );
  }

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      name: json['name'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      taxId: json['taxId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'taxId': taxId,
    };
  }

  Business toEntity() {
    return Business(
      name: name,
      address: address,
      phone: phone,
      email: email,
      taxId: taxId,
    );
  }
}
