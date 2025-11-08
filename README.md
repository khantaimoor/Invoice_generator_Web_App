# Invoice Generator App

A professional invoice generator application built with Flutter using Clean Architecture principles. Create beautiful, customizable invoices with ease and export them as PDFs.

## ✨ Features

### Multi-Screen Flow
- **Animated Home Screen**: Engaging welcome screen with smooth animations
- **Screen 1 - Invoice Details**: Logo upload, invoice info, business & client details
- **Screen 2 - Items Management**: Add, edit, and delete invoice line items
- **Screen 3 - Payment & Summary**: Payment methods, bank details, and PDF export

### Complete Invoice Management
- Logo upload for business branding
- Automatic invoice numbering (INV-YYMMDD-XXXX)
- Date pickers for issue and due dates
- Multiple currency support
- Real-time calculations (subtotal, discounts, shipping, total)
- Item management with quantity, rate, and discount
- Payment method selection
- Conditional bank details form
- Notes and terms & conditions

### PDF Export
- Professional PDF generation
- Preview before saving
- Share functionality
- Includes all invoice details with proper formatting

### UI/UX Excellence
- Material Design 3
- Smooth page transitions
- Loading animations
- Responsive design
- Google Fonts (Poppins & Inter)
- Progress indicators
- Form validation

## 🏗️ Architecture

Built with Clean Architecture following SOLID principles:

- **Presentation Layer**: Screens, widgets, and state management (Cubit)
- **Domain Layer**: Business entities and use cases
- **Data Layer**: Models, repositories, and data sources

## 📦 Dependencies

```yaml
dependencies:
  flutter_bloc: ^8.1.3
  get_it: ^7.6.4
  dartz: ^0.10.1
  equatable: ^2.0.5
  shared_preferences: ^2.2.2
  uuid: ^4.2.2
  intl: ^0.19.0
  google_fonts: ^6.1.0
  flutter_animate: ^4.3.0
  pdf: ^3.10.7
  printing: ^5.11.1
  image_picker: ^1.0.7
  path_provider: ^2.1.2
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.6.0+
- Dart SDK 3.0.0+
- Android Studio / VS Code

### Installation

1. Clone the repository
```bash
git clone https://github.com/yourusername/invoice_generator_app.git
cd invoice_generator_app
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## 📱 Screens

1. **Animated Home Screen**
   - Welcome animation with circular icon drop
   - Feature highlights
   - Create invoice button

2. **Invoice Details Screen**
   - Logo picker
   - Invoice number (auto-generated)
   - Issue date and due date
   - Currency selector
   - Business information form
   - Client information form

3. **Invoice Items Screen**
   - Add/Edit/Delete items
   - Quantity controls
   - Item description, rate, discount
   - Real-time subtotal calculation
   - Empty state with prompt

4. **Invoice Payment Screen**
   - Payment method selection chips
   - Conditional bank details form
   - Shipping cost input
   - Notes and terms fields
   - Invoice summary
   - Preview PDF button
   - Save & Export functionality

## 🎨 Design System

- **Color Scheme**: Material Design 3 with Indigo primary
- **Typography**: Poppins (headings), Inter (body)
- **Animations**: flutter_animate with elastic and slide effects
- **Components**: Custom widgets for consistency

## 📄 License

This project is licensed under the MIT License.
