class AppConstants {
  // App Information
  static const String appName = 'Invoice Generator';
  static const String appVersion = '1.0.0';

  // Currency List
  static const List<String> currencies = [
    'USD - US Dollar',
    'EUR - Euro',
    'GBP - British Pound',
    'JPY - Japanese Yen',
    'AUD - Australian Dollar',
    'CAD - Canadian Dollar',
    'CHF - Swiss Franc',
    'CNY - Chinese Yuan',
    'INR - Indian Rupee',
    'PKR - Pakistani Rupee',
    'AED - UAE Dirham',
    'SAR - Saudi Riyal',
  ];

  // Payment Methods
  static const List<String> paymentMethods = [
    'Bank Transfer',
    'PayPal',
    'UPI',
    'Payment Link',
    'Cash',
  ];

  // Date Format
  static const String dateFormat = 'dd/MM/yyyy';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}
