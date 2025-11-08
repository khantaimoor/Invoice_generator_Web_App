import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_generator_app/core/theme/app_theme.dart';
import 'package:invoice_generator_app/core/di/injection_container.dart';
import 'package:invoice_generator_app/features/invoice/presentation/screens/animated_home_screen.dart';
import 'package:invoice_generator_app/features/invoice/presentation/cubit/invoice_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<InvoiceCubit>(),
      child: MaterialApp(
        title: 'Invoice Generator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AnimatedHomeScreen(),
      ),
    );
  }
}
