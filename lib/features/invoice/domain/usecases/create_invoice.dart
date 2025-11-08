import 'package:dartz/dartz.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/repositories/invoice_repository.dart';

class CreateInvoice {
  final InvoiceRepository repository;

  CreateInvoice(this.repository);

  Future<Either<Exception, void>> call(Invoice invoice) async {
    return await repository.createInvoice(invoice);
  }
}
