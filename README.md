# PersonalCashBook

A native iOS personal finance tracking application built with Swift and SwiftUI, featuring Firebase backend integration for real-time data synchronization.

## Features

### 🔐 Authentication
- Email/Password authentication
- Apple Sign-In integration
- Secure session management
- Auto-login on app launch

### 💰 Transaction Management
- Add income and expense transactions
- Multiple payment modes (Cash, Card, Bank Transfer, Digital Wallet)
- Category-based organization
- Receipt image capture and storage
- Search and filter functionality
- Real-time sync with Cloud Firestore
- Offline support

### 📊 Budget Management
- Create monthly and yearly budgets
- Category-specific budget tracking
- Real-time budget progress monitoring
- Visual progress indicators
- Customizable alert thresholds (50%-95%)
- Budget alerts when spending exceeds thresholds

### 📈 Reports & Analytics
- Financial summary reports
- Category-wise spending breakdown
- Payment mode analysis
- 6-month trend visualization
- PDF export functionality
- Period selection (This Month, Last Month, This Year)

### 🏠 Dashboard
- Current balance display
- Monthly income and expense tracking
- Recent transactions widget
- Budget status summary
- Top spending categories
- Quick action buttons
- Pull-to-refresh

## Technical Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Architecture**: MVVM (Model-View-ViewModel)
- **Minimum iOS Version**: 16.0+
- **Backend**: Firebase
  - Firebase Authentication
  - Cloud Firestore
  - Firebase Storage
  - Firebase Functions

## Project Structure

```
PersonalCashBook/
├── Models/
│   ├── User.swift
│   ├── Transaction.swift
│   ├── Budget.swift
│   └── Category.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── TransactionListViewModel.swift
│   ├── AddTransactionViewModel.swift
│   ├── BudgetViewModel.swift
│   └── DashboardViewModel.swift
├── Views/
│   ├── LoginView.swift
│   ├── SignUpView.swift
│   ├── MainTabView.swift
│   ├── DashboardView.swift
│   ├── TransactionListView.swift
│   ├── AddTransactionView.swift
│   ├── TransactionDetailView.swift
│   ├── BudgetListView.swift
│   ├── CreateBudgetView.swift
│   ├── ReportsView.swift
│   └── Components/
│       ├── BalanceCardView.swift
│       ├── RecentTransactionsView.swift
│       ├── BudgetSummaryView.swift
│       ├── BudgetProgressView.swift
│       └── CategoryPickerView.swift
├── Services/
│   ├── AuthenticationService.swift
│   ├── TransactionService.swift
│   ├── BudgetService.swift
│   ├── StorageService.swift
│   └── ReportService.swift
└── Utilities/
    └── PDFGenerator.swift
```

## Prerequisites

- Xcode 15.0 or later
- iOS 16.0+ deployment target
- macOS 13.0+ (for development)
- CocoaPods or Swift Package Manager
- Firebase account

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd PersonalCashBook
```

### 2. Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new Firebase project or use an existing one
3. Add an iOS app to your Firebase project
   - Bundle ID: `com.yourcompany.PersonalCashBook` (or your custom bundle ID)
4. Download `GoogleService-Info.plist`
5. Add the `GoogleService-Info.plist` file to the `PersonalCashBook` directory in Xcode

### 3. Enable Firebase Services

#### Authentication
1. In Firebase Console, go to Authentication
2. Enable Email/Password sign-in method
3. Enable Apple Sign-In:
   - Add your Apple Developer Team ID
   - Register your App ID with Sign in with Apple capability

#### Cloud Firestore
1. Go to Firestore Database
2. Create a database (start in test mode for development)
3. Set up security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Transactions collection
    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }

    // Budgets collection
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
  }
}
```

#### Firebase Storage
1. Go to Storage
2. Get started with default settings
3. Set up security rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/receipts/{receiptId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. Xcode Configuration

1. Open `PersonalCashBook.xcodeproj` in Xcode
2. Select the PersonalCashBook target
3. In Signing & Capabilities:
   - Select your development team
   - Ensure Bundle Identifier matches Firebase configuration
   - Add "Sign in with Apple" capability

### 5. Install Dependencies

The project uses Swift Package Manager. Dependencies should resolve automatically when you open the project. If not:

1. Go to File > Add Package Dependencies
2. Add Firebase iOS SDK:
   - URL: `https://github.com/firebase/firebase-ios-sdk`
   - Version: 12.3.0 or later
   - Products to add:
     - FirebaseAuth
     - FirebaseFirestore
     - FirebaseStorage
     - FirebaseFunctions

### 6. Build and Run

1. Select a simulator or connected device
2. Press `Cmd + R` or click the Run button
3. The app should build and launch successfully

## Running Tests

### Unit Tests

```bash
# Run unit tests
cmd + U

# Or via command line
xcodebuild test -project PersonalCashBook.xcodeproj -scheme PersonalCashBook -destination 'platform=iOS Simulator,name=iPhone 17'
```

### UI Tests

```bash
# Run UI tests from Xcode Test Navigator
# Or select specific test files and run
```

## Configuration

### Currency Settings

Currently, the app uses USD ($) as the default currency. To change:
1. Update currency formatters in ViewModels
2. Modify `currencyCode` in NumberFormatter instances

### Categories

Default categories are defined in `Category.swift`. To add custom categories:
1. Modify the `predefinedCategories` array
2. Add SF Symbol icons for new categories
3. Choose hex color codes for category colors

## Troubleshooting

### Firebase Configuration Issues

**Problem**: "GoogleService-Info.plist not found"
- **Solution**: Ensure the plist file is added to the Xcode project target

**Problem**: Authentication not working
- **Solution**: Verify Firebase Auth is enabled and bundle ID matches

### Build Errors

**Problem**: "Cannot find FirebaseAuth in scope"
- **Solution**: Clean build folder (Cmd + Shift + K) and rebuild

**Problem**: Signing errors
- **Solution**: Check Development Team is selected in Signing & Capabilities

### Runtime Issues

**Problem**: App crashes on launch
- **Solution**: Check Firebase is properly initialized in `PersonalCashBookApp.swift`

**Problem**: Data not syncing
- **Solution**: Verify internet connection and Firestore security rules

## App Architecture

### MVVM Pattern

The app follows MVVM architecture:
- **Models**: Data structures (Transaction, Budget, User, Category)
- **Views**: SwiftUI views for UI presentation
- **ViewModels**: Business logic and state management

### Data Flow

1. Views observe ViewModels via `@Published` properties
2. ViewModels interact with Services for data operations
3. Services communicate with Firebase backend
4. Real-time listeners update ViewModels automatically
5. ViewModels notify Views of data changes

### Offline Support

- Firestore provides automatic offline persistence
- Data syncs automatically when connection is restored
- Storage service handles receipt image caching

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Code Style

- Follow Swift API Design Guidelines
- Use meaningful variable and function names
- Add comments for complex business logic
- Keep functions small and focused
- Write self-documenting code

## Testing Guidelines

- Write unit tests for ViewModels and Services
- Aim for 80%+ code coverage
- Test edge cases and error scenarios
- Use meaningful test names describing behavior

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Firebase for backend infrastructure
- SwiftUI for modern iOS UI development
- SF Symbols for consistent iconography

## Future Enhancements

- [ ] Recurring transactions
- [ ] Multi-currency support
- [ ] Savings goals tracking
- [ ] AI-powered spending insights
- [ ] CSV/QIF export
- [ ] Home screen widgets
- [ ] Apple Watch app
- [ ] Biometric authentication
- [ ] Dark mode enhancements
- [ ] Localization for multiple languages

## Support

For issues and questions:
- Create an issue in the repository
- Check existing documentation
- Review Firebase console for backend issues

## Version History

### Version 1.0.0 (Current)
- Initial release
- Core transaction management
- Budget tracking and alerts
- Reports and analytics
- Dashboard with real-time updates
- PDF export functionality

---

Built with ❤️ using Swift and SwiftUI
