# ��️ Lunch Token App

A comprehensive digital food token management system built with Flutter, Firebase, and PayPal integration. This app enables users to purchase, manage, and use digital lunch tokens while providing administrators with powerful analytics and management tools.

## ✨ Features

### 🔐 Authentication System
- **User Registration & Login**: Secure email/password authentication
- **Admin Authentication**: Special admin access with dedicated dashboard
- **Firebase Integration**: Robust backend authentication with real-time user management
- **Multi-Role Support**: Separate interfaces for users and administrators

### 💰 Digital Token System
- **Token Purchasing**: Buy lunch tokens using PayPal integration
- **QR Code Generation**: Each token generates a unique QR code for verification
- **Token Status Tracking**: Monitor active, used, and expired tokens
- **Balance Management**: Real-time token balance updates
- **Usage History**: Complete transaction and usage history

### 📱 User Features
- **Intuitive Home Screen**: Dashboard showing token balance and quick actions
- **Token History**: Comprehensive view of all token transactions
- **Profile Management**: User account settings and information
- **Food Menu Browse**: View available food options and pricing
- **Token Usage**: Simple QR code-based token redemption
- **Real-time Updates**: Live synchronization across all devices

### 👨‍💼 Admin Dashboard
- **User Management**: View and manage all registered users
- **Token Analytics**: Real-time statistics and token usage monitoring
- **PayPal Transaction Tracking**: Monitor all payment transactions
- **Interactive Charts**: Visual analytics with purchase trends
- **Revenue Tracking**: Financial overview and reporting
- **System Statistics**: Comprehensive app usage metrics

### 💳 Payment Integration
- **PayPal Sandbox**: Secure payment processing for token purchases
- **Transaction History**: Complete payment and refund tracking
- **Real-time Processing**: Instant token delivery after payment
- **Multiple Payment Options**: Support for various PayPal payment methods

### 🎨 User Experience
- **Responsive Design**: Optimized for mobile, tablet, and desktop
- **Modern UI**: Clean, intuitive interface with Material Design 3
- **Splash Screen**: Animated loading experience
- **Custom Navigation**: Bottom navigation with smooth transitions
- **Loading States**: Professional loading indicators throughout the app

## 🛠️ Technical Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Authentication)
- **Payments**: PayPal REST API
- **State Management**: Provider
- **Charts**: FL Chart
- **QR Codes**: QR Flutter
- **Animations**: Flutter Staggered Animations
- **Fonts**: Google Fonts

## 📋 Prerequisites

Before running this app, ensure you have:

- Flutter SDK (latest stable version)
- Firebase project with Firestore and Authentication enabled
- PayPal Developer account for payment integration
- Android/iOS development environment (for mobile builds)

## 🚀 Installation & Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd lunch-token-app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Configuration
1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable Firestore Database and Authentication
3. Download configuration files:
   - `google-services.json` for Android (place in `android/app/`)
   - `GoogleService-Info.plist` for iOS (place in `ios/Runner/`)
4. Run Firebase CLI setup:
```bash
firebase login
flutterfire configure
```

### 4. PayPal Configuration
1. Create a PayPal Developer account
2. Create a new app in PayPal Developer Dashboard
3. Update PayPal credentials in the app configuration
4. Configure sandbox/production environment settings

### 5. Run the App
```bash
flutter run
```

## 🔧 Configuration

### Firebase Security Rules
The app includes pre-configured Firestore security rules that:
- Allow users to read/write their own data
- Provide admin access for management operations
- Secure payment transaction storage

### Admin Access
Default admin credentials:
- **Email**: `admin@gmail.com`
- **Password**: `admin123`

⚠️ **Important**: Change these credentials in production!

## 📱 Platform Support

- ✅ **Web**: Full responsive web application
- ✅ **Android**: Native Android app
- ✅ **iOS**: Native iOS app  
- ✅ **Windows**: Desktop application
- ✅ **macOS**: Desktop application
- ✅ **Linux**: Desktop application

## 🗂️ Project Structure

```
lib/
├── models/          # Data models (User, Token, Food)
├── screens/         # UI screens
│   ├── admin/       # Admin dashboard screens
│   └── ...          # User screens
├── services/        # Business logic services
│   ├── auth_service.dart
│   ├── token_service.dart
│   ├── admin_service.dart
│   └── paypal_service.dart
├── widgets/         # Reusable UI components
├── utils/           # Constants and utilities
└── main.dart        # App entry point
```

## 🎯 Key Functionalities

### For Users
1. **Register/Login** to access the app
2. **Purchase Tokens** using PayPal integration
3. **View Token Balance** and transaction history
4. **Generate QR Codes** for token usage
5. **Browse Food Menu** and pricing
6. **Track Usage** and expiration dates

### For Administrators
1. **Monitor All Users** and their token usage
2. **View Real-time Analytics** and statistics
3. **Track PayPal Transactions** and revenue
4. **Generate Reports** on app usage
5. **Manage System Settings** and configurations

## 🔒 Security Features

- **Firebase Authentication**: Secure user management
- **Firestore Security Rules**: Data access control
- **Admin Role Verification**: Restricted admin access
- **Payment Security**: PayPal's secure payment processing
- **Data Encryption**: Secure data transmission and storage

## 📊 Analytics & Reporting

The admin dashboard provides:
- **User Growth Statistics**: Track user registration trends
- **Token Usage Analytics**: Monitor token purchase and usage patterns
- **Revenue Tracking**: Financial overview and payment analytics
- **Real-time Updates**: Live data synchronization
- **Interactive Charts**: Visual representation of key metrics

## 🚧 Development Notes

### PayPal Integration
- Currently configured for sandbox environment
- Supports multiple payment methods
- Includes transaction verification and error handling

### Real-time Updates
- Uses Firebase Firestore streams for live data
- Automatic synchronization across all devices
- Efficient state management with Provider

### Responsive Design
- Adaptive layouts for different screen sizes
- Mobile-first design approach
- Desktop and tablet optimizations

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review Firebase and PayPal integration guides

## 🔄 Version History

- **v1.0.0**: Initial release with core features
  - User authentication and registration
  - Token purchasing with PayPal
  - Admin dashboard with analytics
  - Cross-platform support
  - Real-time data synchronization

---

**Built with ❤️ using Flutter and Firebase**
