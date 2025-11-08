import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/usecases/create_invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/usecases/get_invoices.dart';
import 'package:invoice_generator_app/features/invoice/presentation/cubit/invoice_state.dart';

class InvoiceCubit extends Cubit<InvoiceState> {
  final CreateInvoice createInvoice;
  final GetInvoices getInvoices;

  InvoiceCubit({
    required this.createInvoice,
    required this.getInvoices,
  }) : super(InvoiceInitial());

  Future<void> loadInvoices() async {
    emit(InvoiceLoading());

    final result = await getInvoices();

    result.fold(
      (failure) => emit(InvoiceError(failure.toString())),
      (invoices) => emit(InvoiceLoaded(invoices)),
    );
  }

  Future<void> saveInvoice(Invoice invoice) async {
    emit(InvoiceLoading());

    final result = await createInvoice(invoice);

    result.fold(
      (failure) => emit(InvoiceError(failure.toString())),
      (_) {
        emit(InvoiceCreated(invoice));
        loadInvoices(); // Reload invoices after creation
      },
    );
  }
}
