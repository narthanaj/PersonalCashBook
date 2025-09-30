# PersonalCashBook - API Reference

## Table of Contents

1. [ViewModels API](#viewmodels-api)
2. [Services API](#services-api)
3. [Models API](#models-api)
4. [Utilities API](#utilities-api)

---

## ViewModels API

### AuthViewModel

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `currentUser` | `User?` | Currently authenticated user |
| `isAuthenticated` | `Bool` | Authentication state |
| `errorMessage` | `String` | Last error message |
| `showError` | `Bool` | Error alert display flag |
| `isLoading` | `Bool` | Loading state indicator |

#### Methods

##### `signUp(email:password:displayName:)`
Creates a new user account.

```swift
func signUp(email: String, password: String, displayName: String) async
```

**Parameters:**
- `email`: User's email address
- `password`: User's password (minimum 6 characters)
- `displayName`: User's display name

**Throws:** Sets `errorMessage` on failure

**Example:**
```swift
Task {
    await authViewModel.signUp(
        email: "user@example.com",
        password: "password123",
        displayName: "John Doe"
    )
}
```

---

##### `signIn(email:password:)`
Signs in an existing user.

```swift
func signIn(email: String, password: String) async
```

**Parameters:**
- `email`: User's email address
- `password`: User's password

**Example:**
```swift
Task {
    await authViewModel.signIn(
        email: "user@example.com",
        password: "password123"
    )
}
```

---

##### `signInWithApple()`
Initiates Apple Sign-In flow.

```swift
func signInWithApple() async
```

**Example:**
```swift
Button("Sign in with Apple") {
    Task {
        await authViewModel.signInWithApple()
    }
}
```

---

##### `signOut()`
Signs out the current user.

```swift
func signOut()
```

**Example:**
```swift
Button("Sign Out") {
    authViewModel.signOut()
}
```

---

### TransactionListViewModel

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `transactions` | `[Transaction]` | All user transactions |
| `filteredTransactions` | `[Transaction]` | Filtered transaction list |
| `searchText` | `String` | Search query |
| `selectedType` | `TransactionType?` | Transaction type filter |
| `selectedCategory` | `String?` | Category filter |
| `startDate` | `Date?` | Date range start |
| `endDate` | `Date?` | Date range end |
| `isLoading` | `Bool` | Loading state |
| `totalIncome` | `Decimal` | Sum of income |
| `totalExpense` | `Decimal` | Sum of expenses |
| `balance` | `Decimal` | Net balance |

#### Methods

##### `startListening()`
Starts real-time transaction listener.

```swift
func startListening()
```

**Example:**
```swift
.onAppear {
    viewModel.startListening()
}
```

---

##### `stopListening()`
Stops real-time transaction listener.

```swift
func stopListening()
```

**Example:**
```swift
.onDisappear {
    viewModel.stopListening()
}
```

---

##### `deleteTransaction(_:)`
Deletes a transaction.

```swift
func deleteTransaction(_ transaction: Transaction) async
```

**Parameters:**
- `transaction`: Transaction to delete

**Example:**
```swift
Task {
    await viewModel.deleteTransaction(transaction)
}
```

---

##### `groupedTransactions()`
Groups transactions by date.

```swift
func groupedTransactions() -> [Date: [Transaction]]
```

**Returns:** Dictionary of dates to transaction arrays

**Example:**
```swift
let grouped = viewModel.groupedTransactions()
ForEach(grouped.keys.sorted(), id: \.self) { date in
    Section(header: Text(date.formatted())) {
        ForEach(grouped[date] ?? []) { transaction in
            TransactionRow(transaction: transaction)
        }
    }
}
```

---

##### `clearFilters()`
Resets all filters.

```swift
func clearFilters()
```

**Example:**
```swift
Button("Clear Filters") {
    viewModel.clearFilters()
}
```

---

##### `formattedAmount(_:)`
Formats decimal amount as currency.

```swift
func formattedAmount(_ amount: Decimal) -> String
```

**Parameters:**
- `amount`: Decimal amount

**Returns:** Formatted currency string (e.g., "$123.45")

---

### AddTransactionViewModel

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `amount` | `String` | Transaction amount |
| `selectedType` | `TransactionType` | Income or expense |
| `selectedCategory` | `Category?` | Transaction category |
| `selectedPaymentMode` | `PaymentMode` | Payment method |
| `date` | `Date` | Transaction date |
| `note` | `String` | Optional note |
| `receiptImage` | `UIImage?` | Receipt photo |
| `showCategoryPicker` | `Bool` | Category picker display |
| `isLoading` | `Bool` | Save operation state |
| `isFormValid` | `Bool` | Form validation state |

#### Methods

##### `saveTransaction()`
Saves the transaction.

```swift
func saveTransaction() async -> Bool
```

**Returns:** `true` if successful, `false` otherwise

**Example:**
```swift
Button("Save") {
    Task {
        if await viewModel.saveTransaction() {
            dismiss()
        }
    }
}
.disabled(!viewModel.isFormValid)
```

---

##### `initForEditing(_:)`
Initializes form with existing transaction.

```swift
func initForEditing(_ transaction: Transaction)
```

**Parameters:**
- `transaction`: Transaction to edit

**Example:**
```swift
.onAppear {
    if let transaction = existingTransaction {
        viewModel.initForEditing(transaction)
    }
}
```

---

### BudgetViewModel

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `budgetProgress` | `[BudgetProgress]` | All budget progress |
| `activeBudgets` | `[BudgetProgress]` | Active budgets only |
| `budgetsNeedingAlert` | `[BudgetProgress]` | Over-threshold budgets |
| `amount` | `String` | Budget amount |
| `selectedCategory` | `Category?` | Budget category |
| `selectedPeriod` | `BudgetPeriod` | Monthly or yearly |
| `alertThreshold` | `Double` | Alert percentage (0.5-0.95) |
| `overallProgress` | `Double` | Overall budget progress |
| `totalBudgetAmount` | `Decimal` | Sum of all budgets |
| `totalSpent` | `Decimal` | Total spent amount |
| `totalRemaining` | `Decimal` | Remaining budget |

#### Methods

##### `saveBudget()`
Saves or updates a budget.

```swift
func saveBudget() async -> Bool
```

**Returns:** `true` if successful

**Example:**
```swift
Button("Save Budget") {
    Task {
        if await viewModel.saveBudget() {
            dismiss()
        }
    }
}
```

---

##### `deleteBudget(_:)`
Deletes a budget.

```swift
func deleteBudget(_ budget: Budget) async
```

**Parameters:**
- `budget`: Budget to delete

---

##### `initForEditing(_:)`
Initializes form for editing.

```swift
func initForEditing(_ budget: Budget)
```

**Parameters:**
- `budget`: Budget to edit

---

### DashboardViewModel

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `currentBalance` | `Decimal` | Current account balance |
| `monthlyIncome` | `Decimal` | This month's income |
| `monthlyExpense` | `Decimal` | This month's expenses |
| `monthlyBalance` | `Decimal` | This month's net |
| `recentTransactions` | `[Transaction]` | Recent transactions (5) |
| `budgetProgress` | `[BudgetProgress]` | Active budgets |
| `hasActiveBudgets` | `Bool` | Has any active budgets |
| `expenseChangePercentage` | `Double` | Month-over-month change |

#### Methods

##### `refresh()`
Refreshes all dashboard data.

```swift
func refresh()
```

**Example:**
```swift
.refreshable {
    viewModel.refresh()
}
```

---

##### `topSpendingCategories()`
Gets top spending categories.

```swift
func topSpendingCategories() -> [CategoryBreakdown]
```

**Returns:** Array of top 5 spending categories

---

##### `formattedAmount(_:)`
Formats decimal as currency.

```swift
func formattedAmount(_ amount: Decimal) -> String
```

---

##### `formattedPercentage(_:)`
Formats decimal as percentage.

```swift
func formattedPercentage(_ value: Double) -> String
```

**Returns:** Percentage string (e.g., "75%")

---

## Services API

### AuthenticationService

#### Methods

##### `signUp(email:password:)`
Creates a new user account.

```swift
func signUp(email: String, password: String) async throws -> FirebaseAuth.User
```

**Parameters:**
- `email`: User email
- `password`: User password

**Returns:** Firebase User object

**Throws:** `AuthError`

---

##### `signIn(email:password:)`
Authenticates a user.

```swift
func signIn(email: String, password: String) async throws -> FirebaseAuth.User
```

**Throws:** `AuthError`

---

##### `signOut()`
Signs out current user.

```swift
func signOut() throws
```

---

##### `getCurrentUser()`
Gets currently authenticated user.

```swift
func getCurrentUser() -> FirebaseAuth.User?
```

**Returns:** Current user or `nil`

---

### TransactionService

#### Methods

##### `createTransaction(_:)`
Creates a new transaction.

```swift
func createTransaction(_ transaction: Transaction) async throws -> String
```

**Parameters:**
- `transaction`: Transaction to create

**Returns:** Transaction ID

**Throws:** `ServiceError`

**Example:**
```swift
let transaction = Transaction(
    userId: userId,
    type: .expense,
    amount: 50.00,
    category: "Food & Dining",
    paymentMode: .cash,
    date: Date()
)

let id = try await transactionService.createTransaction(transaction)
```

---

##### `updateTransaction(_:)`
Updates an existing transaction.

```swift
func updateTransaction(_ transaction: Transaction) async throws
```

**Parameters:**
- `transaction`: Transaction with updated values

---

##### `deleteTransaction(_:)`
Deletes a transaction.

```swift
func deleteTransaction(_ transactionId: String) async throws
```

**Parameters:**
- `transactionId`: ID of transaction to delete

---

##### `getTransactions(userId:)`
Fetches all user transactions.

```swift
func getTransactions(userId: String) async throws -> [Transaction]
```

**Parameters:**
- `userId`: User ID

**Returns:** Array of transactions

---

##### `listenToTransactions(userId:completion:)`
Sets up real-time listener.

```swift
func listenToTransactions(
    userId: String,
    completion: @escaping ([Transaction]) -> Void
) -> ListenerRegistration
```

**Parameters:**
- `userId`: User ID
- `completion`: Callback with transaction array

**Returns:** Listener registration (call `.remove()` to stop)

**Example:**
```swift
private var listener: ListenerRegistration?

func startListening() {
    listener = transactionService.listenToTransactions(userId: userId) { transactions in
        self.transactions = transactions
    }
}

func stopListening() {
    listener?.remove()
}
```

---

### BudgetService

#### Methods

##### `createBudget(_:)`
Creates a new budget.

```swift
func createBudget(_ budget: Budget) async throws -> String
```

**Returns:** Budget ID

---

##### `updateBudget(_:)`
Updates an existing budget.

```swift
func updateBudget(_ budget: Budget) async throws
```

---

##### `deleteBudget(_:)`
Deletes a budget.

```swift
func deleteBudget(_ budgetId: String) async throws
```

---

##### `getBudgets(userId:)`
Fetches all user budgets.

```swift
func getBudgets(userId: String) async throws -> [Budget]
```

---

##### `getActiveBudgets(userId:)`
Gets currently active budgets.

```swift
func getActiveBudgets(userId: String) async throws -> [Budget]
```

**Returns:** Budgets within date range

---

### StorageService

#### Methods

##### `uploadReceiptImage(_:userId:)`
Uploads receipt image.

```swift
func uploadReceiptImage(_ image: UIImage, userId: String) async throws -> String
```

**Parameters:**
- `image`: Receipt image
- `userId`: User ID

**Returns:** Download URL string

**Example:**
```swift
if let image = receiptImage {
    let url = try await storageService.uploadReceiptImage(image, userId: userId)
    transaction.receiptImageURL = url
}
```

---

##### `deleteReceiptImage(url:)`
Deletes receipt image.

```swift
func deleteReceiptImage(url: String) async throws
```

---

##### `downloadImage(url:)`
Downloads image from URL.

```swift
func downloadImage(url: String) async throws -> UIImage
```

---

### ReportService

#### Methods

##### `generateSummary(transactions:period:)`
Generates financial summary.

```swift
func generateSummary(
    transactions: [Transaction],
    period: DateInterval
) -> FinancialSummary
```

**Parameters:**
- `transactions`: Transaction array
- `period`: Date interval

**Returns:** Financial summary with breakdowns

---

##### `getCategoryBreakdown(transactions:)`
Gets category spending breakdown.

```swift
func getCategoryBreakdown(transactions: [Transaction]) -> [CategoryBreakdown]
```

---

##### `getPaymentModeBreakdown(transactions:)`
Gets payment mode breakdown.

```swift
func getPaymentModeBreakdown(transactions: [Transaction]) -> [PaymentModeBreakdown]
```

---

##### `calculateMonthlyTrend(transactions:months:)`
Calculates monthly spending trends.

```swift
func calculateMonthlyTrend(
    transactions: [Transaction],
    months: Int
) -> [MonthlyTrend]
```

**Parameters:**
- `transactions`: All transactions
- `months`: Number of months to analyze

---

##### `getCurrentMonthPeriod()`
Gets current month date interval.

```swift
func getCurrentMonthPeriod() -> DateInterval
```

---

##### `getLastMonthPeriod()`
Gets last month date interval.

```swift
func getLastMonthPeriod() -> DateInterval
```

---

##### `getCurrentYearPeriod()`
Gets current year date interval.

```swift
func getCurrentYearPeriod() -> DateInterval
```

---

## Models API

### Transaction

#### Properties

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
```

#### Initialization

```swift
let transaction = Transaction(
    userId: "user123",
    type: .expense,
    amount: 45.50,
    category: "Food & Dining",
    paymentMode: .cash,
    date: Date(),
    note: "Lunch with colleagues"
)
```

---

### Budget

#### Properties

```swift
struct Budget: Identifiable, Codable {
    var id: String?
    var userId: String
    var category: String
    var amount: Decimal
    var period: BudgetPeriod
    var startDate: Date
    var endDate: Date
    var alertThreshold: Double // 0.5 to 0.95
    var createdAt: Date
}
```

#### Initialization

```swift
let budget = Budget(
    userId: "user123",
    category: "Food & Dining",
    amount: 500,
    period: .monthly,
    startDate: Date(),
    endDate: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
    alertThreshold: 0.8
)
```

---

### Category

#### Properties

```swift
struct Category: Identifiable, Codable {
    let id: UUID
    let name: String
    let icon: String // SF Symbol name
    let color: String // Hex color
}
```

#### Predefined Categories

```swift
static let predefinedCategories: [Category] = [
    Category(id: UUID(), name: "Food & Dining", icon: "fork.knife", color: "FF6B6B"),
    Category(id: UUID(), name: "Shopping", icon: "cart.fill", color: "4ECDC4"),
    Category(id: UUID(), name: "Transportation", icon: "car.fill", color: "45B7D1"),
    Category(id: UUID(), name: "Entertainment", icon: "tv.fill", color: "96CEB4"),
    Category(id: UUID(), name: "Bills & Utilities", icon: "bolt.fill", color: "FFA07A"),
    Category(id: UUID(), name: "Healthcare", icon: "cross.fill", color: "DDA15E"),
    Category(id: UUID(), name: "Education", icon: "book.fill", color: "BC6C25"),
    Category(id: UUID(), name: "Travel", icon: "airplane", color: "606C38"),
    Category(id: UUID(), name: "Salary", icon: "dollarsign.circle.fill", color: "52B788"),
    Category(id: UUID(), name: "Investments", icon: "chart.line.uptrend.xyaxis", color: "2A9D8F")
]
```

---

### User

#### Properties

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

---

### BudgetProgress

#### Properties

```swift
struct BudgetProgress: Identifiable {
    let id: UUID
    let budget: Budget
    let spent: Decimal
    let remaining: Decimal
    let percentage: Double
    let status: BudgetStatus
}
```

---

### FinancialSummary

#### Properties

```swift
struct FinancialSummary {
    let totalIncome: Decimal
    let totalExpense: Decimal
    let balance: Decimal
    let transactionCount: Int
    let categoryBreakdown: [CategoryBreakdown]
    let paymentModeBreakdown: [PaymentModeBreakdown]
}
```

---

### CategoryBreakdown

#### Properties

```swift
struct CategoryBreakdown: Identifiable {
    let id: UUID
    let category: String
    let amount: Decimal
    let percentage: Double
}
```

---

## Utilities API

### PDFGenerator

#### Methods

##### `generateFinancialSummaryPDF(summary:)`
Generates PDF report.

```swift
@MainActor
static func generateFinancialSummaryPDF(summary: FinancialSummary) -> URL?
```

**Parameters:**
- `summary`: Financial summary data

**Returns:** Temporary file URL or `nil` on error

**Example:**
```swift
Button("Export PDF") {
    Task { @MainActor in
        if let url = PDFGenerator.generateFinancialSummaryPDF(summary: summary) {
            // Share PDF
            shareSheet = ShareSheet(items: [url])
        }
    }
}
```

---

## Enums

### TransactionType

```swift
enum TransactionType: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
}
```

---

### PaymentMode

```swift
enum PaymentMode: String, Codable, CaseIterable {
    case cash = "Cash"
    case card = "Card"
    case bankTransfer = "Bank Transfer"
    case digitalWallet = "Digital Wallet"
}
```

---

### BudgetPeriod

```swift
enum BudgetPeriod: String, Codable, CaseIterable {
    case monthly = "Monthly"
    case yearly = "Yearly"
}
```

---

### BudgetStatus

```swift
enum BudgetStatus {
    case healthy    // < threshold
    case warning    // >= threshold
    case exceeded   // >= 100%

    var icon: String {
        switch self {
        case .healthy: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .exceeded: return "xmark.circle.fill"
        }
    }
}
```

---

## Color Extensions

### Color(hex:)

```swift
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}
```

**Usage:**
```swift
let categoryColor = Color(hex: "FF6B6B")
```

---

## View Modifiers

### `.elevation(_:)`

Applies shadow to views.

```swift
extension View {
    func elevation(_ level: Int) -> some View {
        let shadowRadius: CGFloat
        let shadowOpacity: Double

        switch level {
        case 1:
            shadowRadius = 2
            shadowOpacity = 0.05
        case 2:
            shadowRadius = 5
            shadowOpacity = 0.1
        case 3:
            shadowRadius = 10
            shadowOpacity = 0.15
        default:
            shadowRadius = 0
            shadowOpacity = 0
        }

        return self.shadow(
            color: .black.opacity(shadowOpacity),
            radius: shadowRadius,
            x: 0,
            y: shadowRadius / 2
        )
    }
}
```

**Usage:**
```swift
VStack {
    // Content
}
.elevation(2)
```

---

## Error Handling

### Common Errors

```swift
enum ServiceError: LocalizedError {
    case networkError
    case invalidData
    case unauthorized
    case notFound
    case serverError

    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Network connection failed. Please check your internet."
        case .invalidData:
            return "Invalid data received from server."
        case .unauthorized:
            return "You are not authorized to perform this action."
        case .notFound:
            return "Resource not found."
        case .serverError:
            return "Server error occurred. Please try again later."
        }
    }
}
```

---

**Last Updated:** October 2025
**Version:** 1.0.0
