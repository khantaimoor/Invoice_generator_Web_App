import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:invoice_generator_app/core/theme/app_theme.dart';
import 'package:invoice_generator_app/core/constants/app_constants.dart';
import 'package:invoice_generator_app/core/utils/formatters.dart';
import 'package:invoice_generator_app/core/utils/page_transitions.dart';
import 'package:invoice_generator_app/core/utils/file_picker_web.dart';
import 'package:invoice_generator_app/core/widgets/custom_text_field.dart';
import 'package:invoice_generator_app/core/widgets/section_card.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/business.dart';
import 'package:invoice_generator_app/features/invoice/domain/entities/client.dart';
import 'package:invoice_generator_app/features/invoice/presentation/screens/invoice_items_screen.dart';

class InvoiceDetailsScreen extends StatefulWidget {
  const InvoiceDetailsScreen({super.key});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  // Controllers
  final _invoiceNumberController = TextEditingController();
  final _issueDateController = TextEditingController();
  final _dueDateController = TextEditingController();

  // Business controllers
  final _businessNameController = TextEditingController();
  final _businessAddressController = TextEditingController();
  final _businessPhoneController = TextEditingController();
  final _businessEmailController = TextEditingController();
  final _businessTaxIdController = TextEditingController();

  // Client controllers
  final _clientNameController = TextEditingController();
  final _clientAddressController = TextEditingController();
  final _clientPhoneController = TextEditingController();
  final _clientEmailController = TextEditingController();
  final _clientTaxIdController = TextEditingController();

  // State variables
  String? _logoPath;
  // ignore: unused_field
  Uint8List? _logoBytes; // For web platform - will be used in PDF generation
  DateTime _issueDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  String _selectedCurrency = AppConstants.currencies[0];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController.text = InvoiceNumberGenerator.generate();
    _issueDateController.text = DateFormatter.formatDate(_issueDate);
    _dueDateController.text = DateFormatter.formatDate(_dueDate);
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _issueDateController.dispose();
    _dueDateController.dispose();
    _businessNameController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessEmailController.dispose();
    _businessTaxIdController.dispose();
    _clientNameController.dispose();
    _clientAddressController.dispose();
    _clientPhoneController.dispose();
    _clientEmailController.dispose();
    _clientTaxIdController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final result = await CrossPlatformFilePicker.pickImage();

    if (result != null) {
      setState(() {
        _logoPath = result['path'] as String?;
        _logoBytes = result['bytes'] as Uint8List?;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isIssueDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isIssueDate ? _issueDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isIssueDate) {
          _issueDate = picked;
          _issueDateController.text = DateFormatter.formatDate(picked);
        } else {
          _dueDate = picked;
          _dueDateController.text = DateFormatter.formatDate(picked);
        }
      });
    }
  }

  void _proceedToItems() async {
    // Validation
    if (_businessNameController.text.isEmpty ||
        _businessAddressController.text.isEmpty ||
        _businessPhoneController.text.isEmpty ||
        _businessEmailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all business details'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_clientNameController.text.isEmpty ||
        _clientAddressController.text.isEmpty ||
        _clientPhoneController.text.isEmpty ||
        _clientEmailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all client details'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate loading
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    final business = Business(
      name: _businessNameController.text,
      address: _businessAddressController.text,
      phone: _businessPhoneController.text,
      email: _businessEmailController.text,
      taxId: _businessTaxIdController.text,
    );

    final client = Client(
      name: _clientNameController.text,
      address: _clientAddressController.text,
      phone: _clientPhoneController.text,
      email: _clientEmailController.text,
      taxId: _clientTaxIdController.text,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      AppPageTransitions.slideFromRight(
        InvoiceItemsScreen(
          invoiceNumber: _invoiceNumberController.text,
          logoPath: _logoPath,
          issueDate: _issueDate,
          dueDate: _dueDate,
          currency: _selectedCurrency,
          business: business,
          client: client,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Details'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress Indicator
                _ProgressIndicator(currentStep: 1, totalSteps: 3),

                const SizedBox(height: 24),

                // Logo and Invoice Details Section
                SectionCard(
                  title: 'Invoice Information',
                  subtitle: 'Basic details about the invoice',
                  child: Column(
                    children: [
                      // Logo Upload with Hero Animation
                      GestureDetector(
                        onTap: _pickLogo,
                        child: Hero(
                          tag: 'invoice_logo_${_invoiceNumberController.text}',
                          child: Container(
                            height: isSmallScreen ? 120 : 150,
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.borderColor,
                                width: 2,
                              ),
                            ),
                            child: _logoPath != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: kIsWeb
                                        ? Image.network(
                                            _logoPath!,
                                            fit: BoxFit.contain,
                                          )
                                        : Image.file(
                                            File(_logoPath!),
                                            fit: BoxFit.contain,
                                          ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_rounded,
                                        size: isSmallScreen ? 48 : 60,
                                        color: AppTheme.primaryColor,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Add Company Logo',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Tap to upload',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  AppTheme.textSecondaryColor,
                                            ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ).animate().scale(duration: 400.ms),

                      const SizedBox(height: 24),

                      CustomTextField(
                        label: 'Invoice Number',
                        hint: 'INV-001',
                        controller: _invoiceNumberController,
                        prefixIcon: const Icon(Icons.tag_rounded),
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Issue Date',
                              hint: 'Select date',
                              controller: _issueDateController,
                              readOnly: true,
                              onTap: () => _selectDate(context, true),
                              suffixIcon: const Icon(Icons.calendar_today),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CustomTextField(
                              label: 'Due Date',
                              hint: 'Select date',
                              controller: _dueDateController,
                              readOnly: true,
                              onTap: () => _selectDate(context, false),
                              suffixIcon: const Icon(Icons.calendar_today),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Currency',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedCurrency,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.attach_money_rounded),
                            ),
                            items: AppConstants.currencies.map((currency) {
                              return DropdownMenuItem(
                                value: currency,
                                child: Text(currency),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedCurrency = value;
                                });
                              }
                            },
                          ).animate().fadeIn(duration: 400.ms),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Business Details Section
                SectionCard(
                  title: 'Invoice From',
                  subtitle: 'Your business details',
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Business Name',
                        hint: 'Enter your business name',
                        controller: _businessNameController,
                        prefixIcon: const Icon(Icons.business_rounded),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Address',
                        hint: 'Enter business address',
                        controller: _businessAddressController,
                        prefixIcon: const Icon(Icons.location_on_rounded),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Phone',
                        hint: 'Enter phone number',
                        controller: _businessPhoneController,
                        prefixIcon: const Icon(Icons.phone_rounded),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Email',
                        hint: 'Enter email address',
                        controller: _businessEmailController,
                        prefixIcon: const Icon(Icons.email_rounded),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Tax ID (Optional)',
                        hint: 'Enter tax identification number',
                        controller: _businessTaxIdController,
                        prefixIcon: const Icon(Icons.receipt_long_rounded),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Client Details Section
                SectionCard(
                  title: 'Bill To',
                  subtitle: 'Client details',
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Client Name',
                        hint: 'Enter client name',
                        controller: _clientNameController,
                        prefixIcon: const Icon(Icons.person_rounded),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Address',
                        hint: 'Enter client address',
                        controller: _clientAddressController,
                        prefixIcon: const Icon(Icons.location_on_rounded),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Phone',
                        hint: 'Enter phone number',
                        controller: _clientPhoneController,
                        prefixIcon: const Icon(Icons.phone_rounded),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Email',
                        hint: 'Enter email address',
                        controller: _clientEmailController,
                        prefixIcon: const Icon(Icons.email_rounded),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Tax ID (Optional)',
                        hint: 'Enter tax identification number',
                        controller: _clientTaxIdController,
                        prefixIcon: const Icon(Icons.receipt_long_rounded),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Next Button
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _proceedToItems,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Next: Add Items',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  ),
                ).animate().scale(duration: 400.ms, delay: 200.ms),

                const SizedBox(height: 32),
              ],
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Processing...',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _ProgressIndicator({
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep - 1;

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index < totalSteps - 1 ? 8 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: isCompleted || isCurrent
                  ? AppTheme.primaryColor
                  : AppTheme.borderColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ).animate().scale(duration: 400.ms, delay: (index * 100).ms),
        );
      }),
    );
  }
}
