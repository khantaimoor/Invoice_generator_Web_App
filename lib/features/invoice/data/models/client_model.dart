import 'package:invoice_generator_app/features/invoice/domain/entities/client.dart';

class ClientModel extends Client {
  const ClientModel({
    required super.name,
    required super.address,
    required super.phone,
    required super.email,
    required super.taxId,
  });

  factory ClientModel.fromEntity(Client client) {
    return ClientModel(
      name: client.name,
      address: client.address,
      phone: client.phone,
      email: client.email,
      taxId: client.taxId,
    );
  }

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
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

  Client toEntity() {
    return Client(
      name: name,
      address: address,
      phone: phone,
      email: email,
      taxId: taxId,
    );
  }
}
