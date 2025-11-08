import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/services/pdf_service.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_item.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/bank_details.dart';
import '../cubit/invoice_cubit.dart';

class InvoicePaymentScreen extends StatefulWidget {
  final String? logoPath;
  final String invoiceNumber;
  final DateTime issueDate;
  final DateTime dueDate;
  final String currency;
  final String businessName;
  final String businessAddress;
  final String businessPhone;
  final String businessEmail;
  final String businessTaxId;
  final String clientName;
  final String clientAddress;
  final String clientPhone;
  final String clientEmail;
  final String clientTaxId;
  final List<InvoiceItem> items;

  const InvoicePaymentScreen({
    super.key,
    this.logoPath,
    required this.invoiceNumber,
    required this.issueDate,
    required this.dueDate,
    required this.currency,
    required this.businessName,
    required this.businessAddress,
    required this.businessPhone,
    required this.businessEmail,
    required this.businessTaxId,
    required this.clientName,
    required this.clientAddress,
    required this.clientPhone,
    required this.clientEmail,
    required this.clientTaxId,
    required this.items,
  });

  @override
  State<InvoicePaymentScreen> createState() => _InvoicePaymentScreenState();
}

class _InvoicePaymentScreenState extends State<InvoicePaymentScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  String _selectedPaymentMethod = '';
  final _shippingController = TextEditingController(text: '0.0');
  final _notesController = TextEditingController();
  final _termsController = TextEditingController();

  // Bank Details Controllers
  final _bankNameController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountTypeController = TextEditingController();
  final _ibanController = TextEditingController();
  final _swiftController = TextEditingController();

  bool _isLoading = false;
  bool _showBankDetails = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _shippingController.dispose();
    _notesController.dispose();
    _termsController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _accountTypeController.dispose();
    _ibanController.dispose();
    _swiftController.dispose();
    super.dispose();
  }

  double get _subtotal {
    return widget.items.fold(0.0, (sum, item) => sum + item.total);
  }

  double get _shippingCost {
    return double.tryParse(_shippingController.text) ?? 0.0;
  }

  double get _totalAmount {
    return _subtotal + _shippingCost;
  }

  void _onPaymentMethodSelected(String method) {
    setState(() {
      _selectedPaymentMethod = method;
      _showBankDetails = method == 'Bank Transfer';
    });
  }

  Future<void> _generateAndPreviewPdf() async {
    final invoice = _createInvoice();

    setState(() => _isLoading = true);

    try {
      await PdfService.previewPdf(invoice);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveInvoice() async {
    if (_selectedPaymentMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment method'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_showBankDetails && !_validateBankDetails()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final invoice = _createInvoice();

      context.read<InvoiceCubit>().createInvoice(invoice);

      // Generate and save PDF (works for both web and mobile)
      await PdfService.generateAndSaveInvoicePdf(invoice);

      if (mounted) {
        setState(() => _isLoading = false);

        // Show success dialog
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving invoice: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _validateBankDetails() {
    if (_bankNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter bank name'),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }

    if (_accountHolderController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter account holder name'),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }

    if (_accountNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter account number'),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }

    return true;
  }

  Invoice _createInvoice() {
    return Invoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      logoPath: widget.logoPath,
      invoiceNumber: widget.invoiceNumber,
      issueDate: widget.issueDate,
      dueDate: widget.dueDate,
      currency: widget.currency,
      business: Business(
        name: widget.businessName,
        address: widget.businessAddress,
        phone: widget.businessPhone,
        email: widget.businessEmail,
        taxId: widget.businessTaxId,
      ),
      client: Client(
        name: widget.clientName,
        address: widget.clientAddress,
        phone: widget.clientPhone,
        email: widget.clientEmail,
        taxId: widget.clientTaxId,
      ),
      items: widget.items,
      shippingCost: _shippingCost,
      paymentMethod: _selectedPaymentMethod,
      bankDetails: _showBankDetails
          ? BankDetails(
              bankName: _bankNameController.text.trim(),
              accountHolderName: _accountHolderController.text.trim(),
              accountNumber: _accountNumberController.text.trim(),
              accountType: _accountTypeController.text.trim(),
              iban: _ibanController.text.trim(),
              swiftCode: _swiftController.text.trim(),
            )
          : null,
      notes: _notesController.text.trim(),
      termsAndConditions: _termsController.text.trim(),
      createdAt: DateTime.now(),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 50,
                  color: Colors.green.shade700,
                ),
              )
                  .animate()
                  .scale(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(),
              const SizedBox(height: 24),
              Text(
                'Invoice Created!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your invoice has been successfully created and saved.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close dialog
                        Navigator.of(context).pop(); // Go back to items screen
                        Navigator.of(context)
                            .pop(); // Go back to details screen
                        Navigator.of(context).pop(); // Go back to home screen
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.of(context).pop(); // Close dialog
                        if (!mounted) return;
                        setState(() => _isLoading = true);

                        // Capture ScaffoldMessenger before async gap
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final invoice = _createInvoice();
                          await PdfService.sharePdf(invoice);
                        } catch (e) {
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Error sharing PDF: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _isLoading = false);
                          }
                        }
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Share PDF'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment & Summary'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress Indicator
                _ProgressIndicator(currentStep: 3)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: -0.2, end: 0),

                const SizedBox(height: 24),

                // Payment Method Section
                SectionCard(
                  title: 'Payment Method',
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: AppConstants.paymentMethods.map((method) {
                          final isSelected = _selectedPaymentMethod == method;
                          return _PaymentMethodChip(
                            label: method,
                            isSelected: isSelected,
                            onTap: () => _onPaymentMethodSelected(method),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1, end: 0),

                const SizedBox(height: 20),

                // Bank Details (Conditional)
                if (_showBankDetails) ...[
                  SectionCard(
                    title: 'Bank Details',
                    child: Column(
                      children: [
                        CustomTextField(
                          label: 'Bank Name',
                          hint: 'Enter bank name',
                          controller: _bankNameController,
                          prefixIcon: const Icon(Icons.account_balance),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Account Holder Name',
                          hint: 'Enter account holder name',
                          controller: _accountHolderController,
                          prefixIcon: const Icon(Icons.person),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Account Number',
                          hint: 'Enter account number',
                          controller: _accountNumberController,
                          prefixIcon: const Icon(Icons.numbers),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Account Type (Optional)',
                          hint: 'e.g., Checking, Savings',
                          controller: _accountTypeController,
                          prefixIcon: const Icon(Icons.category),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'IBAN (Optional)',
                          hint: 'Enter IBAN',
                          controller: _ibanController,
                          prefixIcon: const Icon(Icons.payments),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'SWIFT Code (Optional)',
                          hint: 'Enter SWIFT code',
                          controller: _swiftController,
                          prefixIcon: const Icon(Icons.code),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),
                ],

                // Additional Details Section
                SectionCard(
                  title: 'Additional Details',
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Shipping Cost',
                        hint: 'Enter shipping cost',
                        controller: _shippingController,
                        prefixIcon: const Icon(Icons.local_shipping),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Notes (Optional)',
                        hint: 'Add any additional notes',
                        controller: _notesController,
                        prefixIcon: const Icon(Icons.note),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Terms & Conditions (Optional)',
                        hint: 'Enter terms and conditions',
                        controller: _termsController,
                        prefixIcon: const Icon(Icons.description),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1, end: 0),

                const SizedBox(height: 20),

                // Summary Section
                SectionCard(
                  title: 'Invoice Summary',
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Invoice Number',
                        value: widget.invoiceNumber,
                      ),
                      const Divider(height: 24),
                      _SummaryRow(
                        label: 'Issue Date',
                        value: DateFormatter.formatDate(widget.issueDate),
                      ),
                      const Divider(height: 24),
                      _SummaryRow(
                        label: 'Due Date',
                        value: DateFormatter.formatDate(widget.dueDate),
                      ),
                      const Divider(height: 24),
                      _SummaryRow(
                        label: 'Items',
                        value: '${widget.items.length}',
                      ),
                      const Divider(height: 24),
                      _SummaryRow(
                        label: 'Subtotal',
                        value: CurrencyFormatter.formatAmount(
                          _subtotal,
                          widget.currency,
                        ),
                      ),
                      const Divider(height: 24),
                      _SummaryRow(
                        label: 'Shipping',
                        value: CurrencyFormatter.formatAmount(
                          _shippingCost,
                          widget.currency,
                        ),
                      ),
                      const Divider(height: 24, thickness: 2),
                      _SummaryRow(
                        label: 'Total Amount',
                        value: CurrencyFormatter.formatAmount(
                          _totalAmount,
                          widget.currency,
                        ),
                        isTotal: true,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _generateAndPreviewPdf,
                        icon: const Icon(Icons.preview),
                        label: const Text('Preview PDF'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _isLoading ? null : _saveInvoice,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Invoice'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 32),
              ],
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Processing...',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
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

  const _ProgressIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StepIndicator(
            stepNumber: 1,
            label: 'Details',
            isCompleted: currentStep > 1,
            isActive: currentStep == 1,
          ),
        ),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep > 1
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
          ),
        ),
        Expanded(
          child: _StepIndicator(
            stepNumber: 2,
            label: 'Items',
            isCompleted: currentStep > 2,
            isActive: currentStep == 2,
          ),
        ),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep > 2
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
          ),
        ),
        Expanded(
          child: _StepIndicator(
            stepNumber: 3,
            label: 'Payment',
            isCompleted: false,
            isActive: currentStep == 3,
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int stepNumber;
  final String label;
  final bool isCompleted;
  final bool isActive;

  const _StepIndicator({
    required this.stepNumber,
    required this.label,
    required this.isCompleted,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color backgroundColor;
    Color textColor;
    Widget icon;

    if (isCompleted) {
      backgroundColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onPrimary;
      icon = Icon(Icons.check, color: textColor, size: 16);
    } else if (isActive) {
      backgroundColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onPrimary;
      icon = Text(
        '$stepNumber',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
    } else {
      backgroundColor = Colors.grey.shade300;
      textColor = Colors.grey.shade600;
      icon = Text(
        '$stepNumber',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: icon),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? theme.colorScheme.primary : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              size: 20,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 18 : 14,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: isTotal ? 18 : 14,
                color: isTotal ? Theme.of(context).colorScheme.primary : null,
              ),
        ),
      ],
    );
  }
}
