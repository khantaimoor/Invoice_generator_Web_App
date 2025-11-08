import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String accountType;
  final String iban;
  final String swiftCode;

  const BankDetails({
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    this.accountType = '',
    this.iban = '',
    this.swiftCode = '',
  });

  BankDetails copyWith({
    String? bankName,
    String? accountHolderName,
    String? accountNumber,
    String? accountType,
    String? iban,
    String? swiftCode,
  }) {
    return BankDetails(
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountType: accountType ?? this.accountType,
      iban: iban ?? this.iban,
      swiftCode: swiftCode ?? this.swiftCode,
    );
  }

  @override
  List<Object?> get props => [
        bankName,
        accountHolderName,
        accountNumber,
        accountType,
        iban,
        swiftCode,
      ];
}
