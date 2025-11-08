# 📱 Invoice Generator App

A professional, feature-rich invoice generator application built with **Flutter** using **Clean Architecture** principles. This app helps businesses create beautiful, detailed invoices with ease.

## ✨ Features

### 📋 Invoice Details
- **Company Logo Upload**: Add your company's logo to personalize invoices
- **Auto-Generated Invoice Numbers**: Unique invoice numbers are automatically generated
- **Date Management**: 
  - Issue Date with calendar picker
  - Due Date with calendar picker
  - Horizontal animated date selectors
- **Multi-Currency Support**: Choose from 12+ currencies including USD, EUR, GBP, JPY, INR, PKR, AED, SAR, and more

### 🏢 Business Information
- Business Name
- Complete Address
- Phone Number
- Email Address
- Tax ID / Registration Number

### 👤 Client Details
- Client Name
- Complete Address
- Phone Number
- Email Address
- Tax ID / Registration Number

### 📦 Items Management
- Add multiple items to invoice
- For each item:
  - Description
  - Quantity (with animated increment/decrement controls)
  - Rate/Price
  - Discount Percentage
  - Automatic calculation of item total
- Visual item cards with all details
- Easy item removal

### 💰 Calculations
- Automatic subtotal calculation
- Shipping cost input
- Discount application with percentage
- **Real-time total amount calculation**
- Currency-formatted amounts

### 💳 Payment Methods
Multiple payment options:
- Bank Transfer
- PayPal
- UPI
- Payment Link
- Cash

### 🏦 Bank Details (for Bank Transfer)
- Bank Name
- Account Holder Name
- Account Number
- Account Type (Savings/Checking)
- IBAN (Optional)
- SWIFT Code (Optional)

### 📝 Additional Information
- Notes section for additional details
- Terms & Conditions section
- Both support multi-line text

### 🎨 UI/UX Features
- **Smooth Animations**: Using flutter_animate for delightful interactions
- **Responsive Design**: Adapts to different screen sizes
- **Google Fonts**: Beautiful typography with Poppins and Inter fonts
- **Modern Design**: Material Design 3 with custom theme
- **Form Validation**: Ensures all required fields are filled
- **Visual Feedback**: Snackbars for user actions

## 🏗️ Architecture

This app follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── di/             # Dependency injection setup
│   ├── theme/          # App theme and styling
│   ├── utils/          # Utility functions and formatters
│   └── widgets/        # Reusable UI components
│
├── features/
│   └── invoice/
│       ├── data/
│       │   ├── datasources/    # Local data source implementation
│       │   ├── models/         # Data models with JSON serialization
│       │   └── repositories/   # Repository implementations
│       │
│       ├── domain/
│       │   ├── entities/       # Business entities
│       │   ├── repositories/   # Repository interfaces
│       │   └── usecases/       # Business logic use cases
│       │
│       └── presentation/
│           ├── cubit/          # State management (BLoC pattern)
│           ├── screens/        # UI screens
│           └── widgets/        # Feature-specific widgets
```

### Architecture Layers

#### 1. **Presentation Layer**
- UI screens and widgets
- State management using Cubit (BLoC pattern)
- User interaction handling

#### 2. **Domain Layer**
- Business entities (Invoice, Business, Client, etc.)
- Use cases for business logic
- Repository interfaces
- **No dependencies on external frameworks**

#### 3. **Data Layer**
- Data models with JSON serialization
- Repository implementations
- Local data storage using SharedPreferences

## 📦 Dependencies

```yaml
dependencies:
  # State Management
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Dependency Injection
  get_it: ^7.6.4
  
  # Functional Programming
  dartz: ^0.10.1
  
  # UI & Animations
  google_fonts: ^6.1.0
  lottie: ^3.0.0
  flutter_animate: ^4.3.0
  
  # Image Handling
  image_picker: ^1.0.5
  
  # Date & Time
  intl: ^0.19.0
  
  # Local Storage
  shared_preferences: ^2.2.2
  
  # UUID Generation
  uuid: ^4.2.2
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.6.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd invoice_generator_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

## 🎯 How to Use

1. **Launch the app** - You'll see the home screen with a welcome message
2. **Click "Create New Invoice"** - Navigate to the invoice creation screen
3. **Add Company Logo** - Tap on the logo area to upload your company logo
4. **Fill Invoice Details**:
   - Invoice number is auto-generated
   - Select issue and due dates
   - Choose currency
5. **Add Business Details** - Fill in your business information
6. **Add Client Details** - Fill in client information
7. **Add Items**:
   - Click "Add Item"
   - Enter description, quantity, rate, and discount
   - Item total is calculated automatically
8. **Enter Shipping Cost** - If applicable
9. **Select Payment Method** - Choose how the invoice will be paid
10. **Add Bank Details** - If bank transfer is selected
11. **Add Notes & Terms** - Optional additional information
12. **Save Invoice** - Click the save button

## 🎨 Design Highlights

### Color Scheme
- **Primary**: Indigo (#6366F1)
- **Secondary**: Purple (#8B5CF6)
- **Accent**: Green (#10B981)
- **Background**: Light Gray (#F9FAFB)

### Typography
- **Headings**: Poppins (Bold/SemiBold)
- **Body Text**: Inter (Regular/Medium)

### Animations
- Fade-in effects for smooth content appearance
- Slide animations for better UX
- Scale animations for interactive elements
- Animated form fields

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🔮 Future Enhancements

- [ ] PDF generation and export
- [ ] Email invoice functionality
- [ ] Invoice templates
- [ ] Invoice list and history
- [ ] Edit existing invoices
- [ ] Delete invoices
- [ ] Search and filter invoices
- [ ] Cloud sync
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Invoice analytics and reports

## 👨‍💻 Code Quality

- **Clean Architecture**: Separation of concerns
- **SOLID Principles**: Maintainable and scalable code
- **State Management**: BLoC/Cubit pattern
- **Type Safety**: Strong typing with Dart
- **Error Handling**: Proper exception handling
- **Code Organization**: Well-structured folders

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📧 Contact

For questions or feedback, please reach out to [your-email@example.com]

---

**Built with ❤️ using Flutter**
