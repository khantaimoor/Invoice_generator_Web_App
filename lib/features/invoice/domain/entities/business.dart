import 'package:equatable/equatable.dart';

class Business extends Equatable {
  final String name;
  final String address;
  final String phone;
  final String email;
  final String taxId;

  const Business({
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    required this.taxId,
  });

  Business copyWith({
    String? name,
    String? address,
    String? phone,
    String? email,
    String? taxId,
  }) {
    return Business(
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      taxId: taxId ?? this.taxId,
    );
  }

  @override
  List<Object?> get props => [name, address, phone, email, taxId];
}
