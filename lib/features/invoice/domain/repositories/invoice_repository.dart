import 'package:dartz/dartz.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';

abstract class InvoiceRepository {
  Future<Either<Exception, void>> createInvoice(Invoice invoice);
  Future<Either<Exception, List<Invoice>>> getInvoices();
  Future<Either<Exception, Invoice>> getInvoiceById(String id);
  Future<Either<Exception, void>> updateInvoice(Invoice invoice);
  Future<Either<Exception, void>> deleteInvoice(String id);
}
