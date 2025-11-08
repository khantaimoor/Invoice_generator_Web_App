import 'package:dartz/dartz.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/repositories/invoice_repository.dart';
import 'package:invoice_generator_app/features/invoice/data/datasources/invoice_local_datasource.dart';
import 'package:invoice_generator_app/features/invoice/data/models/invoice_model.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceLocalDataSource localDataSource;

  InvoiceRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Exception, void>> createInvoice(Invoice invoice) async {
    try {
      final invoiceModel = InvoiceModel.fromEntity(invoice);
      await localDataSource.cacheInvoice(invoiceModel);
      return const Right(null);
    } catch (e) {
      return Left(Exception('Failed to create invoice: $e'));
    }
  }

  @override
  Future<Either<Exception, List<Invoice>>> getInvoices() async {
    try {
      final invoiceModels = await localDataSource.getCachedInvoices();
      final invoices = invoiceModels.map((model) => model.toEntity()).toList();

      // Sort by creation date (newest first)
      invoices.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return Right(invoices);
    } catch (e) {
      return Left(Exception('Failed to get invoices: $e'));
    }
  }

  @override
  Future<Either<Exception, Invoice>> getInvoiceById(String id) async {
    try {
      final invoiceModel = await localDataSource.getCachedInvoiceById(id);

      if (invoiceModel != null) {
        return Right(invoiceModel.toEntity());
      } else {
        return Left(Exception('Invoice not found'));
      }
    } catch (e) {
      return Left(Exception('Failed to get invoice: $e'));
    }
  }

  @override
  Future<Either<Exception, void>> updateInvoice(Invoice invoice) async {
    try {
      final invoiceModel = InvoiceModel.fromEntity(invoice);
      await localDataSource.cacheInvoice(invoiceModel);
      return const Right(null);
    } catch (e) {
      return Left(Exception('Failed to update invoice: $e'));
    }
  }

  @override
  Future<Either<Exception, void>> deleteInvoice(String id) async {
    try {
      await localDataSource.deleteCachedInvoice(id);
      return const Right(null);
    } catch (e) {
      return Left(Exception('Failed to delete invoice: $e'));
    }
  }
}
