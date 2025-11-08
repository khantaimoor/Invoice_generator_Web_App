import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:invoice_generator_app/features/invoice/data/datasources/invoice_local_datasource.dart';
import 'package:invoice_generator_app/features/invoice/data/repositories/invoice_repository_impl.dart';
import 'package:invoice_generator_app/features/invoice/domain/repositories/invoice_repository.dart';
import 'package:invoice_generator_app/features/invoice/domain/usecases/create_invoice.dart';
import 'package:invoice_generator_app/features/invoice/domain/usecases/get_invoices.dart';
import 'package:invoice_generator_app/features/invoice/presentation/cubit/invoice_cubit.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // Data sources
  sl.registerSingleton<InvoiceLocalDataSource>(
    InvoiceLocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerSingleton<InvoiceRepository>(
    InvoiceRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerSingleton(CreateInvoice(sl()));
  sl.registerSingleton(GetInvoices(sl()));

  // Cubits
  sl.registerFactory(
    () => InvoiceCubit(
      createInvoice: sl(),
      getInvoices: sl(),
    ),
  );
}
