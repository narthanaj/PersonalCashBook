# PersonalCashBook - Technical Documentation

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Models](#models)
3. [ViewModels](#viewmodels)
4. [Views](#views)
5. [Services](#services)
6. [Utilities](#utilities)
7. [Data Flow](#data-flow)
8. [Firebase Integration](#firebase-integration)
9. [Testing Strategy](#testing-strategy)
10. [Performance Considerations](#performance-considerations)

---

## Architecture Overview

PersonalCashBook follows the **MVVM (Model-View-ViewModel)** architecture pattern, which provides:

- Clear separation of concerns
- Testable business logic
- Reactive data binding
- Maintainable codebase

### Architecture Diagram

```
┌─────────────────────────────────────────────────┐
│                    Views                         │
│  (SwiftUI - UI Layer)                           │
│  - LoginView, DashboardView, etc.               │
└────────────────┬────────────────────────────────┘
                 │ @Published / @ObservedObject
                 ▼
┌─────────────────────────────────────────────────┐
│                ViewModels                        │
│  (Business Logic & State Management)            │
│  - AuthViewModel, TransactionListViewModel      │
└────────────────┬────────────────────────────────┘
                 │ Async/Await
                 ▼
┌─────────────────────────────────────────────────┐
│                 Services                         │
│  (Data Layer - Firebase Communication)          │
│  - AuthenticationService, TransactionService    │
└────────────────┬────────────────────────────────┘
                 │ Firebase SDK
                 ▼
┌─────────────────────────────────────────────────┐
│              Firebase Backend                    │
│  - Authentication, Firestore, Storage           │
└─────────────────────────────────────────────────┘
```

---

## Models

### 1. User Model

**File:** `Models/User.swift`

```swift
struct User: Identifiable, Codable {
    var id: String
    var email: String
    var displayName: String
    var photoURL: String?
    var createdAt: Date
    var balance: Decimal
}
```

**Purpose:** Represents a user account in the system.

**Properties:**
- `id`: Firebase Auth UID
- `email`: User's email address
- `displayName`: User's display name
- `photoURL`: Optional profile picture URL
- `createdAt`: Account creation timestamp
- `balance`: Current account balance

---

### 2. Transaction Model

**File:** `Models/Transaction.swift`

```swift
struct Transaction: Identifiable, Codable {
    var id: String?
    var userId: String
    var type: TransactionType
    var amount: Decimal
    var category: String
    var paymentMode: PaymentMode
    var date: Date
    var note: String?
    var receiptImageURL: String?
    var createdAt: Date
}

enum TransactionType: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
}

enum PaymentMode: String, Codable, CaseIterable {
    case cash = "Cash"
    case card = "Card"
    case bankTransfer = "Bank Transfer"
    case digitalWallet = "Digital Wallet"
}
```

**Purpose:** Represents a financial transaction (income or expense).

**Key Features:**
- Supports both income and expense types
- Multiple payment modes
- Optional receipt image attachment
- Category-based organization
- Timestamp tracking

---

### 3. Budget Model

**File:** `Models/Budget.swift`

```swift
struct Budget: Identifiable, Codable {
    var id: String?
    var userId: String
    var category: String
    var amount: Decimal
    var period: BudgetPeriod
    var startDate: Date
    var endDate: Date
    var alertThreshold: Double
    var createdAt: Date
}

enum BudgetPeriod: String, Codable, CaseIterable {
    case monthly = "Monthly"
    case yearly = "Yearly"
}

struct BudgetProgress: Identifiable {
    let id: UUID
    let budget: Budget
    let spent: Decimal
    let remaining: Decimal
    let percentage: Double
    let status: BudgetStatus
}

enum BudgetStatus {
    case healthy
    case warning
    case exceeded

    var icon: String {
        switch self {
        case .healthy: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .exceeded: return "xmark.circle.fill"
        }
    }
}
```

**Purpose:** Represents spending budgets with progress tracking.

**Key Features:**
- Monthly and yearly budget periods
- Customizable alert thresholds (50-95%)
- Real-time progress calculation
- Status indicators (healthy, warning, exceeded)

---

### 4. Category Model

**File:** `Models/Category.swift`

```swift
struct Category: Identifiable, Codable {
    let id: UUID
    let name: String
    let icon: String
    let color: String

    static let predefinedCategories: [Category] = [
        Category(id: UUID(), name: "Food & Dining", icon: "fork.knife", color: "FF6B6B"),
        Category(id: UUID(), name: "Shopping", icon: "cart.fill", color: "4ECDC4"),
        // ... more categories
    ]
}
```

**Purpose:** Defines transaction categories with visual styling.

**Key Features:**
- SF Symbol icons for visual consistency
- Hex color codes for category identification
- Predefined set of common categories

---

## ViewModels

### 1. AuthViewModel

**File:** `ViewModels/AuthViewModel.swift`

**Responsibilities:**
- User authentication (login, sign up, sign out)
- Apple Sign-In integration
- Session management
- User state observation

**Key Properties:**
```swift
@Published var currentUser: User?
@Published var isAuthenticated = false
@Published var errorMessage = ""
@Published var isLoading = false
```

**Key Methods:**
```swift
func signUp(email: String, password: String, displayName: String) async
func signIn(email: String, password: String) async
func signInWithApple() async
func signOut()
func checkAuthState()
```

**Usage Pattern:**
```swift
@StateObject private var authViewModel = AuthViewModel()

Button("Sign In") {
    Task {
        await authViewModel.signIn(email: email, password: password)
    }
}
```

---

### 2. TransactionListViewModel

**File:** `ViewModels/TransactionListViewModel.swift`

**Responsibilities:**
- Transaction list management
- Search and filter functionality
- Real-time data synchronization
- Transaction CRUD operations

**Key Properties:**
```swift
@Published var transactions: [Transaction] = []
@Published var filteredTransactions: [Transaction] = []
@Published var searchText = ""
@Published var selectedType: TransactionType?
@Published var selectedCategory: String?
@Published var startDate: Date?
@Published var endDate: Date?
@Published var isLoading = false
```

**Key Methods:**
```swift
func startListening()
func stopListening()
func deleteTransaction(_ transaction: Transaction) async
func groupedTransactions() -> [Date: [Transaction]]
func applyFilters()
```

**Real-time Listener:**
```swift
private func startListening() {
    guard let userId = Auth.auth().currentUser?.uid else { return }

    listener = transactionService.db
        .collection("transactions")
        .whereField("userId", isEqualTo: userId)
        .order(by: "date", descending: true)
        .addSnapshotListener { [weak self] snapshot, error in
            // Handle updates
        }
}
```

---

### 3. AddTransactionViewModel

**File:** `ViewModels/AddTransactionViewModel.swift`

**Responsibilities:**
- Transaction form management
- Form validation
- Image upload handling
- Transaction creation

**Key Properties:**
```swift
@Published var amount = ""
@Published var selectedType: TransactionType = .expense
@Published var selectedCategory: Category?
@Published var selectedPaymentMode: PaymentMode = .cash
@Published var date = Date()
@Published var note = ""
@Published var receiptImage: UIImage?
@Published var showCategoryPicker = false
@Published var isLoading = false
```

**Form Validation:**
```swift
var isFormValid: Bool {
    guard let amountValue = Decimal(string: amount),
          amountValue > 0,
          selectedCategory != nil else {
        return false
    }
    return true
}
```

---

### 4. BudgetViewModel

**File:** `ViewModels/BudgetViewModel.swift`

**Responsibilities:**
- Budget list management
- Budget creation and editing
- Progress calculation
- Alert monitoring

**Key Properties:**
```swift
@Published var budgetProgress: [BudgetProgress] = []
@Published var amount = ""
@Published var selectedCategory: Category?
@Published var selectedPeriod: BudgetPeriod = .monthly
@Published var alertThreshold: Double = 0.8
@Published var isLoading = false
```

**Progress Calculation:**
```swift
private func calculateProgress(for budget: Budget) -> BudgetProgress {
    let spent = calculateSpent(budget: budget)
    let remaining = budget.amount - spent
    let percentage = Double(truncating: spent as NSNumber) /
                    Double(truncating: budget.amount as NSNumber)

    let status: BudgetStatus
    if percentage >= 1.0 {
        status = .exceeded
    } else if percentage >= budget.alertThreshold {
        status = .warning
    } else {
        status = .healthy
    }

    return BudgetProgress(
        id: UUID(),
        budget: budget,
        spent: spent,
        remaining: remaining,
        percentage: percentage,
        status: status
    )
}
```

---

### 5. DashboardViewModel

**File:** `ViewModels/DashboardViewModel.swift`

**Responsibilities:**
- Dashboard data aggregation
- Balance calculation
- Recent transactions management
- Budget summary

**Key Properties:**
```swift
@Published var currentBalance: Decimal = 0
@Published var monthlyIncome: Decimal = 0
@Published var monthlyExpense: Decimal = 0
@Published var monthlyBalance: Decimal = 0
@Published var recentTransactions: [Transaction] = []
@Published var budgetProgress: [BudgetProgress] = []
@Published var expenseChangePercentage: Double = 0
```

**Data Aggregation:**
```swift
private func calculateMonthlyStats() {
    let calendar = Calendar.current
    let now = Date()

    let currentMonthTransactions = transactions.filter { transaction in
        calendar.isDate(transaction.date, equalTo: now, toGranularity: .month)
    }

    monthlyIncome = currentMonthTransactions
        .filter { $0.type == .income }
        .reduce(0) { $0 + $1.amount }

    monthlyExpense = currentMonthTransactions
        .filter { $0.type == .expense }
        .reduce(0) { $0 + $1.amount }

    monthlyBalance = monthlyIncome - monthlyExpense
}
```

---

## Views

### View Hierarchy

```
MainTabView (Root)
├── DashboardView
│   ├── BalanceCardView
│   ├── BudgetSummaryView
│   ├── RecentTransactionsView
│   └── AddTransactionView (Sheet)
├── TransactionListView
│   ├── TransactionRowView
│   ├── TransactionDetailView
│   ├── FilterView (Sheet)
│   └── AddTransactionView (Sheet)
├── BudgetListView
│   ├── BudgetProgressView
│   └── CreateBudgetView (Sheet)
├── ReportsView
│   └── PDFGenerator
└── SettingsView
```

---

### 1. DashboardView

**Purpose:** Main overview screen showing financial summary.

**Key Features:**
- Balance card with gradient background
- Monthly income/expense summary
- Recent transactions list
- Budget status indicators
- Quick add transaction button

**State Management:**
```swift
@StateObject private var viewModel = DashboardViewModel()
@State private var showAddTransaction = false
```

---

### 2. TransactionListView

**Purpose:** Comprehensive transaction list with search and filter.

**Key Features:**
- Grouped by date
- Search functionality
- Multi-criteria filtering
- Swipe to delete
- Pull to refresh
- Empty state handling

**Filter Options:**
- Transaction type (Income/Expense)
- Category
- Date range
- Payment mode

---

### 3. BudgetListView

**Purpose:** Budget management and monitoring.

**Key Features:**
- Visual progress indicators
- Alert notifications
- Overall budget summary
- Budget CRUD operations
- Context menu for edit/delete

**Progress Visualization:**
```swift
GeometryReader { geometry in
    ZStack(alignment: .leading) {
        Rectangle()
            .fill(Color(.systemGray4))
            .frame(height: 16)
            .cornerRadius(8)

        Rectangle()
            .fill(progressColor)
            .frame(width: min(geometry.size.width * CGFloat(percentage),
                            geometry.size.width), height: 16)
            .cornerRadius(8)
            .animation(.easeInOut(duration: 0.5), value: percentage)
    }
}
```

---

### 4. ReportsView

**Purpose:** Financial analytics and export.

**Key Features:**
- Period selection (Month/Year)
- Financial summary
- Category breakdown
- Payment mode analysis
- Monthly trends (6 months)
- PDF export

**Data Visualization:**
- Progress bars for categories
- Trend indicators
- Color-coded amounts

---

## Services

### 1. AuthenticationService

**File:** `Services/AuthenticationService.swift`

**Purpose:** Firebase Authentication wrapper.

**Key Methods:**
```swift
func signUp(email: String, password: String) async throws -> FirebaseAuth.User
func signIn(email: String, password: String) async throws -> FirebaseAuth.User
func signOut() throws
func getCurrentUser() -> FirebaseAuth.User?
func updateProfile(displayName: String?, photoURL: URL?) async throws
```

**Error Handling:**
```swift
enum AuthError: Error {
    case invalidEmail
    case weakPassword
    case userNotFound
    case wrongPassword
    case networkError
}
```

---

### 2. TransactionService

**File:** `Services/TransactionService.swift`

**Purpose:** Firestore transaction operations.

**Key Methods:**
```swift
func createTransaction(_ transaction: Transaction) async throws -> String
func updateTransaction(_ transaction: Transaction) async throws
func deleteTransaction(_ transactionId: String) async throws
func getTransactions(userId: String) async throws -> [Transaction]
func listenToTransactions(userId: String, completion: @escaping ([Transaction]) -> Void) -> ListenerRegistration
```

**Firestore Structure:**
```
transactions/
  └── {transactionId}
      ├── userId: String
      ├── type: String
      ├── amount: Number
      ├── category: String
      ├── paymentMode: String
      ├── date: Timestamp
      ├── note: String?
      ├── receiptImageURL: String?
      └── createdAt: Timestamp
```

---

### 3. BudgetService

**File:** `Services/BudgetService.swift`

**Purpose:** Budget CRUD and monitoring.

**Key Methods:**
```swift
func createBudget(_ budget: Budget) async throws -> String
func updateBudget(_ budget: Budget) async throws
func deleteBudget(_ budgetId: String) async throws
func getBudgets(userId: String) async throws -> [Budget]
func checkBudgetAlerts(userId: String) async throws -> [Budget]
```

**Alert Logic:**
```swift
func checkBudgetAlerts(userId: String) async throws -> [Budget] {
    let budgets = try await getBudgets(userId: userId)
    let transactions = try await transactionService.getTransactions(userId: userId)

    return budgets.filter { budget in
        let spent = calculateSpent(budget: budget, transactions: transactions)
        let percentage = Double(truncating: spent as NSNumber) /
                        Double(truncating: budget.amount as NSNumber)
        return percentage >= budget.alertThreshold
    }
}
```

---

### 4. StorageService

**File:** `Services/StorageService.swift`

**Purpose:** Firebase Storage for receipt images.

**Key Methods:**
```swift
func uploadReceiptImage(_ image: UIImage, userId: String) async throws -> String
func deleteReceiptImage(url: String) async throws
func downloadImage(url: String) async throws -> UIImage
```

**Upload Process:**
```swift
func uploadReceiptImage(_ image: UIImage, userId: String) async throws -> String {
    guard let imageData = image.jpegData(compressionQuality: 0.7) else {
        throw StorageError.invalidImage
    }

    let fileName = "\(UUID().uuidString).jpg"
    let storageRef = storage.reference()
        .child("users/\(userId)/receipts/\(fileName)")

    let metadata = StorageMetadata()
    metadata.contentType = "image/jpeg"

    _ = try await storageRef.putDataAsync(imageData, metadata: metadata)
    let downloadURL = try await storageRef.downloadURL()

    return downloadURL.absoluteString
}
```

---

### 5. ReportService

**File:** `Services/ReportService.swift`

**Purpose:** Financial report generation.

**Key Methods:**
```swift
func generateSummary(transactions: [Transaction], period: DateInterval) -> FinancialSummary
func getCategoryBreakdown(transactions: [Transaction]) -> [CategoryBreakdown]
func getPaymentModeBreakdown(transactions: [Transaction]) -> [PaymentModeBreakdown]
func calculateMonthlyTrend(transactions: [Transaction], months: Int) -> [MonthlyTrend]
```

**Report Data Structures:**
```swift
struct FinancialSummary {
    let totalIncome: Decimal
    let totalExpense: Decimal
    let balance: Decimal
    let transactionCount: Int
    let categoryBreakdown: [CategoryBreakdown]
    let paymentModeBreakdown: [PaymentModeBreakdown]
}

struct CategoryBreakdown: Identifiable {
    let id = UUID()
    let category: String
    let amount: Decimal
    let percentage: Double
}
```

---

## Utilities

### PDFGenerator

**File:** `Utilities/PDFGenerator.swift`

**Purpose:** Generate PDF reports for financial summaries.

**Key Method:**
```swift
static func generateFinancialSummaryPDF(summary: FinancialSummary) -> URL?
```

**PDF Structure:**
1. Header with report title and date
2. Financial summary table
3. Category breakdown chart
4. Payment mode analysis
5. Footer with generation timestamp

**Implementation:**
```swift
@MainActor
static func generateFinancialSummaryPDF(summary: FinancialSummary) -> URL? {
    let pdfRenderer = UIGraphicsPDFRenderer(bounds: pageRect)

    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("FinancialReport_\(Date().timeIntervalSince1970).pdf")

    do {
        try pdfRenderer.writePDF(to: url) { context in
            context.beginPage()

            // Draw header
            drawHeader(in: context)

            // Draw summary
            drawSummary(summary: summary, in: context)

            // Draw breakdowns
            drawCategoryBreakdown(summary: summary, in: context)
        }
        return url
    } catch {
        print("Error generating PDF: \(error)")
        return nil
    }
}
```

---

## Data Flow

### Transaction Creation Flow

```
1. User fills AddTransactionView form
2. User taps "Save" button
3. AddTransactionViewModel validates form
4. ViewModel calls TransactionService.createTransaction()
5. Service uploads receipt image (if any) to Firebase Storage
6. Service creates document in Firestore transactions collection
7. Firestore triggers real-time listener
8. TransactionListViewModel receives update
9. TransactionListViewModel updates @Published transactions array
10. Views automatically refresh via SwiftUI bindings
11. Dashboard recalculates balance and statistics
```

### Budget Alert Flow

```
1. User creates/edits transaction
2. Transaction saved to Firestore
3. BudgetViewModel listener detects change
4. ViewModel recalculates budget progress
5. If spending >= alertThreshold:
   - Update budget status to .warning or .exceeded
   - Display visual alert in BudgetListView
   - Show notification on Dashboard
6. User can view detailed budget progress
```

---

## Firebase Integration

### Security Rules Best Practices

**Firestore Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // User can only read/write their own data
    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
                          resource.data.userId == request.auth.uid;
      allow create: if request.auth != null &&
                    request.resource.data.userId == request.auth.uid;
    }

    match /budgets/{budgetId} {
      allow read, write: if request.auth != null &&
                          resource.data.userId == request.auth.uid;
      allow create: if request.auth != null &&
                    request.resource.data.userId == request.auth.uid;
    }
  }
}
```

**Storage Rules:**
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/receipts/{receiptId} {
      // User can only access their own receipts
      allow read, write: if request.auth != null &&
                          request.auth.uid == userId;

      // Limit file size to 5MB
      allow write: if request.resource.size < 5 * 1024 * 1024;

      // Only allow image files
      allow write: if request.resource.contentType.matches('image/.*');
    }
  }
}
```

---

## Testing Strategy

### Unit Tests

**Location:** `PersonalCashBookTests/`

**Coverage Areas:**
1. **ViewModel Tests**
   - Form validation logic
   - Data transformation
   - Calculation accuracy
   - State management

2. **Service Tests**
   - CRUD operations
   - Error handling
   - Data parsing

3. **Model Tests**
   - Codable conformance
   - Computed properties
   - Edge cases

**Example Test:**
```swift
@MainActor
final class BudgetViewModelTests: XCTestCase {
    var viewModel: BudgetViewModel!

    override func setUp() {
        super.setUp()
        viewModel = BudgetViewModel()
    }

    func testFormValidation_WithValidData_ReturnsTrue() {
        // Arrange
        viewModel.amount = "100.50"
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .monthly

        // Act
        let isValid = viewModel.isFormValid

        // Assert
        XCTAssertTrue(isValid)
    }

    func testFormValidation_WithInvalidAmount_ReturnsFalse() {
        // Arrange
        viewModel.amount = "-50"
        viewModel.selectedCategory = Category.predefinedCategories.first

        // Act
        let isValid = viewModel.isFormValid

        // Assert
        XCTAssertFalse(isValid)
    }
}
```

---

### UI Tests

**Location:** `PersonalCashBookUITests/`

**Test Scenarios:**
1. **Login Flow**
   - Valid credentials
   - Invalid credentials
   - Error handling

2. **Transaction Creation**
   - Form completion
   - Validation errors
   - Success confirmation

3. **Budget Creation**
   - Budget setup
   - Alert threshold configuration
   - Period selection

**Example UI Test:**
```swift
final class AddTransactionUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testAddTransaction_WithValidData_SavesSuccessfully() {
        // Navigate to add transaction
        app.buttons["Add Transaction"].tap()

        // Fill form
        app.textFields["Amount"].tap()
        app.textFields["Amount"].typeText("50.00")

        app.buttons["Category"].tap()
        app.buttons["Food & Dining"].tap()

        // Save
        app.buttons["Save"].tap()

        // Verify success
        XCTAssertTrue(app.navigationBars["Transactions"].exists)
    }
}
```

---

## Performance Considerations

### 1. Real-time Listener Optimization

**Problem:** Multiple listeners can cause performance issues.

**Solution:**
```swift
// Stop listening when view disappears
.onDisappear {
    viewModel.stopListening()
}

// Use weak self to prevent retain cycles
listener = db.collection("transactions")
    .addSnapshotListener { [weak self] snapshot, error in
        guard let self = self else { return }
        // Handle updates
    }
```

---

### 2. Image Optimization

**Problem:** Large images affect upload speed and storage costs.

**Solution:**
```swift
// Compress images before upload
func compressImage(_ image: UIImage) -> Data? {
    // Start with 0.7 quality
    var compression: CGFloat = 0.7
    var imageData = image.jpegData(compressionQuality: compression)

    // Reduce quality if still too large (> 1MB)
    while let data = imageData, data.count > 1_000_000 && compression > 0.1 {
        compression -= 0.1
        imageData = image.jpegData(compressionQuality: compression)
    }

    return imageData
}
```

---

### 3. Query Optimization

**Problem:** Loading all transactions can be slow.

**Solution:**
```swift
// Use pagination
func loadMoreTransactions() {
    db.collection("transactions")
        .order(by: "date", descending: true)
        .limit(to: 20)
        .start(afterDocument: lastDocument)
        .getDocuments { snapshot, error in
            // Handle results
        }
}

// Index frequently queried fields
// Create Firestore indexes for:
// - userId + date (descending)
// - userId + category
// - userId + type + date
```

---

### 4. Memory Management

**Best Practices:**
```swift
// 1. Use [weak self] in closures
Task { [weak self] in
    guard let self = self else { return }
    await self.loadData()
}

// 2. Cancel tasks when view disappears
private var loadTask: Task<Void, Never>?

func loadData() {
    loadTask = Task {
        // Load data
    }
}

func cleanup() {
    loadTask?.cancel()
}

// 3. Limit array sizes
var recentTransactions: [Transaction] {
    Array(transactions.prefix(5))
}
```

---

## Best Practices Summary

### 1. Code Organization
- Group files by feature/layer
- Use meaningful names
- Keep files under 400 lines
- Extract reusable components

### 2. State Management
- Use `@Published` for mutable state
- Use `@StateObject` for ViewModel ownership
- Use `@ObservedObject` for passed ViewModels
- Avoid redundant state

### 3. Error Handling
- Always handle async errors
- Provide user-friendly error messages
- Log errors for debugging
- Implement retry mechanisms

### 4. Testing
- Aim for 80%+ code coverage
- Test business logic thoroughly
- Mock Firebase services in tests
- Use meaningful test names

### 5. Security
- Never store sensitive data in code
- Validate all user inputs
- Implement proper Firestore rules
- Use HTTPS for all requests

---

## Troubleshooting Guide

### Common Issues

**1. Build Errors**
- Clean build folder: `Cmd + Shift + K`
- Reset package caches: `File > Packages > Reset Package Caches`
- Check Swift version compatibility

**2. Firebase Connection Issues**
- Verify GoogleService-Info.plist is in project
- Check bundle identifier matches Firebase config
- Ensure Firebase is initialized in AppDelegate

**3. Real-time Updates Not Working**
- Check internet connection
- Verify Firestore security rules
- Ensure listener is properly attached
- Check for memory leaks preventing updates

**4. Image Upload Failures**
- Verify Storage rules are configured
- Check file size limits
- Ensure proper image compression
- Validate network connectivity

---

## Future Improvements

### Planned Features
1. **Recurring Transactions**
   - Auto-create transactions on schedule
   - Support various frequencies (daily, weekly, monthly)

2. **Multi-currency Support**
   - Currency conversion API integration
   - Per-transaction currency selection

3. **Advanced Analytics**
   - Spending trends and predictions
   - AI-powered insights
   - Customizable charts

4. **Widgets**
   - Home screen balance widget
   - Recent transactions widget
   - Budget progress widget

5. **Sync & Backup**
   - iCloud backup integration
   - Export to CSV/Excel
   - Import from bank statements

---

## Contact & Support

For technical questions or contributions:
- Review this documentation
- Check inline code comments
- Refer to Firebase documentation
- Create GitHub issues for bugs

---

**Last Updated:** October 2025
**Version:** 1.0.0
