import 'package:dartz/dartz.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/repositories/invoice_repository.dart';

class GetInvoices {
  final InvoiceRepository repository;

  GetInvoices(this.repository);

  Future<Either<Exception, List<Invoice>>> call() async {
    return await repository.getInvoices();
  }
}
