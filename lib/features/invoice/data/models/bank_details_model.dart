import 'package:invoice_generator_app/features/invoice/domain/entities/bank_details.dart';

class BankDetailsModel extends BankDetails {
  const BankDetailsModel({
    required super.bankName,
    required super.accountHolderName,
    required super.accountNumber,
    super.accountType,
    super.iban,
    super.swiftCode,
  });

  factory BankDetailsModel.fromEntity(BankDetails bankDetails) {
    return BankDetailsModel(
      bankName: bankDetails.bankName,
      accountHolderName: bankDetails.accountHolderName,
      accountNumber: bankDetails.accountNumber,
      accountType: bankDetails.accountType,
      iban: bankDetails.iban,
      swiftCode: bankDetails.swiftCode,
    );
  }

  factory BankDetailsModel.fromJson(Map<String, dynamic> json) {
    return BankDetailsModel(
      bankName: json['bankName'] as String,
      accountHolderName: json['accountHolderName'] as String,
      accountNumber: json['accountNumber'] as String,
      accountType: json['accountType'] as String? ?? '',
      iban: json['iban'] as String? ?? '',
      swiftCode: json['swiftCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'accountHolderName': accountHolderName,
      'accountNumber': accountNumber,
      'accountType': accountType,
      'iban': iban,
      'swiftCode': swiftCode,
    };
  }

  BankDetails toEntity() {
    return BankDetails(
      bankName: bankName,
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      accountType: accountType,
      iban: iban,
      swiftCode: swiftCode,
    );
  }
}
