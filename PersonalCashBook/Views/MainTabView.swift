//
//  MainTabView.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import SwiftUI
import FirebaseAuth

struct MainTabView: View {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Dashboard")
                }

            TransactionListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Transactions")
                }

            BudgetListView()
                .tabItem {
                    Image(systemName: "chart.pie.fill")
                    Text("Budgets")
                }

            ReportsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Reports")
                }

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
        }
    }
}

// MARK: - Placeholder Views for Phase 1

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var selectedTab = 0
    @State private var showAddTransaction = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Balance Card
                    BalanceCardView(
                        balance: viewModel.currentBalance,
                        monthlyIncome: viewModel.monthlyIncome,
                        monthlyExpense: viewModel.monthlyExpense,
                        viewModel: viewModel
                    )
                    .padding(.horizontal)

                    // Budget Summary
                    if viewModel.hasActiveBudgets {
                        BudgetSummaryView(
                            budgetProgress: viewModel.budgetProgress,
                            viewModel: viewModel,
                            onViewAll: {
                                selectedTab = 2 // Navigate to Budgets tab
                            }
                        )
                    }

                    // Top Spending Categories
                    if !viewModel.topSpendingCategories().isEmpty {
                        topCategoriesView
                    }

                    // Recent Transactions
                    RecentTransactionsView(
                        transactions: viewModel.recentTransactions,
                        viewModel: viewModel,
                        onViewAll: {
                            selectedTab = 1 // Navigate to Transactions tab
                        }
                    )
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddTransaction = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .refreshable {
                viewModel.refresh()
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
        }
    }

    private var topCategoriesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Spending This Month")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(viewModel.topSpendingCategories(), id: \.id) { breakdown in
                    HStack {
                        HStack(spacing: 8) {
                            if let category = Category.predefinedCategories.first(where: { $0.name == breakdown.category }) {
                                Image(systemName: category.icon)
                                    .foregroundColor(Color(hex: category.color))
                                    .font(.caption)

                                Text(breakdown.category)
                                    .font(.subheadline)
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(viewModel.formattedAmount(breakdown.amount))
                                .font(.subheadline)
                                .fontWeight(.semibold)

                            Text("\(Int(breakdown.percentage * 100))%")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct TransactionListView: View {
    @StateObject private var viewModel = TransactionListViewModel()
    @State private var showAddTransaction = false

    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading && viewModel.filteredTransactions.isEmpty {
                    ProgressView()
                } else if viewModel.filteredTransactions.isEmpty {
                    emptyStateView
                } else {
                    transactionsList
                }
            }
            .navigationTitle("Transactions")
            .searchable(text: $viewModel.searchText, prompt: "Search transactions")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        viewModel.showFilterSheet = true
                    }) {
                        Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddTransaction = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
            .sheet(isPresented: $viewModel.showFilterSheet) {
                FilterView(viewModel: viewModel)
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Transactions")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Add your first transaction to start tracking your finances")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)

            Button(action: {
                showAddTransaction = true
            }) {
                Text("Add Transaction")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.top, 20)
        }
    }

    private var transactionsList: some View {
        List {
            summarySection

            ForEach(viewModel.sortedDates(), id: \.self) { date in
                Section(header: Text(viewModel.relativeDateString(date))) {
                    ForEach(viewModel.groupedTransactions()[date] ?? []) { transaction in
                        NavigationLink(destination: TransactionDetailView(transaction: transaction)) {
                            TransactionRowView(transaction: transaction, viewModel: viewModel)
                        }
                    }
                    .onDelete { indexSet in
                        let transactions = viewModel.groupedTransactions()[date] ?? []
                        for index in indexSet {
                            Task {
                                await viewModel.deleteTransaction(transactions[index])
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var summarySection: some View {
        Section {
            VStack(spacing: 16) {
                HStack {
                    SummaryCard(
                        title: "Income",
                        amount: viewModel.formattedAmount(viewModel.totalIncome),
                        color: .green,
                        icon: "arrow.down.circle.fill"
                    )

                    SummaryCard(
                        title: "Expense",
                        amount: viewModel.formattedAmount(viewModel.totalExpense),
                        color: .red,
                        icon: "arrow.up.circle.fill"
                    )
                }

                Divider()

                HStack {
                    Text("Balance")
                        .font(.headline)
                    Spacer()
                    Text(viewModel.formattedAmount(viewModel.balance))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(viewModel.balance >= 0 ? .green : .red)
                }
            }
            .padding(.vertical, 8)
        }
    }
}

struct TransactionRowView: View {
    let transaction: Transaction
    let viewModel: TransactionListViewModel

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(getCategoryColor().opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: getCategoryIcon())
                    .foregroundColor(getCategoryColor())
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category)
                    .font(.headline)

                if let note = transaction.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(viewModel.formattedAmount(transaction.amount))
                    .font(.headline)
                    .foregroundColor(transaction.type == .income ? .green : .red)

                Text(transaction.paymentMode.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func getCategoryIcon() -> String {
        Category.predefinedCategories.first(where: { $0.name == transaction.category })?.icon ?? "tag.fill"
    }

    private func getCategoryColor() -> Color {
        if let category = Category.predefinedCategories.first(where: { $0.name == transaction.category }) {
            return Color(hex: category.color)
        }
        return .blue
    }
}

struct SummaryCard: View {
    let title: String
    let amount: String
    let color: Color
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(amount)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct FilterView: View {
    @ObservedObject var viewModel: TransactionListViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section("Transaction Type") {
                    Picker("Type", selection: $viewModel.selectedType) {
                        Text("All").tag(TransactionType?(nil))
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(TransactionType?(type))
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Category") {
                    Picker("Category", selection: $viewModel.selectedCategory) {
                        Text("All").tag(String?(nil))
                        ForEach(Category.predefinedCategories) { category in
                            Text(category.name).tag(String?(category.name))
                        }
                    }
                }

                Section("Date Range") {
                    DatePicker("From", selection: Binding(
                        get: { viewModel.startDate ?? Date() },
                        set: { viewModel.startDate = $0 }
                    ), displayedComponents: .date)

                    DatePicker("To", selection: Binding(
                        get: { viewModel.endDate ?? Date() },
                        set: { viewModel.endDate = $0 }
                    ), displayedComponents: .date)

                    Button("Clear Dates") {
                        viewModel.startDate = nil
                        viewModel.endDate = nil
                    }
                }

                Section {
                    Button("Clear All Filters") {
                        viewModel.clearFilters()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Filter Transactions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct BudgetListView: View {
    @StateObject private var viewModel = BudgetViewModel()
    @State private var showCreateBudget = false
    @State private var budgetToDelete: Budget?
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading && viewModel.budgetProgress.isEmpty {
                    ProgressView()
                } else if viewModel.budgetProgress.isEmpty {
                    emptyStateView
                } else {
                    budgetsList
                }
            }
            .navigationTitle("Budgets")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateBudget = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showCreateBudget) {
                CreateBudgetView(viewModel: viewModel)
            }
            .alert("Delete Budget", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let budget = budgetToDelete {
                        Task {
                            await viewModel.deleteBudget(budget)
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to delete this budget?")
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.pie")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Budgets")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Create your first budget to track your spending")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)

            Button(action: {
                showCreateBudget = true
            }) {
                Text("Create Budget")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.top, 20)
        }
    }

    private var budgetsList: some View {
        ScrollView {
            VStack(spacing: 20) {
                if !viewModel.budgetsNeedingAlert.isEmpty {
                    alertsSection
                }

                overallSummarySection

                activeBudgetsSection
            }
            .padding()
        }
    }

    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                Text("Budget Alerts")
                    .font(.headline)
            }

            ForEach(viewModel.budgetsNeedingAlert, id: \.budget.id) { progress in
                HStack {
                    Image(systemName: progress.status.icon)
                        .foregroundColor(progress.status == .warning ? .orange : .red)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(progress.budget.category)
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        Text("\(viewModel.formattedAmount(progress.spent)) of \(viewModel.formattedAmount(progress.budget.amount))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Text(viewModel.formattedPercentage(progress.percentage))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(progress.status == .warning ? .orange : .red)
                }
                .padding()
                .background(progress.status == .warning ? Color.orange.opacity(0.1) : Color.red.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    private var overallSummarySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Overall Budget")
                    .font(.headline)
                Spacer()
                Text(viewModel.formattedPercentage(viewModel.overallProgress))
                    .font(.headline)
                    .foregroundColor(viewModel.overallProgress >= 1.0 ? .red : viewModel.overallProgress >= 0.8 ? .orange : .green)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray4))
                        .frame(height: 16)
                        .cornerRadius(8)

                    Rectangle()
                        .fill(viewModel.overallProgress >= 1.0 ? Color.red : viewModel.overallProgress >= 0.8 ? Color.orange : Color.green)
                        .frame(width: min(geometry.size.width * CGFloat(viewModel.overallProgress), geometry.size.width), height: 16)
                        .cornerRadius(8)
                        .animation(.easeInOut(duration: 0.5), value: viewModel.overallProgress)
                }
            }
            .frame(height: 16)

            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text("Total Budget")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(viewModel.formattedAmount(viewModel.totalBudgetAmount))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 30)

                VStack(spacing: 4) {
                    Text("Spent")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(viewModel.formattedAmount(viewModel.totalSpent))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 30)

                VStack(spacing: 4) {
                    Text("Remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(viewModel.formattedAmount(viewModel.totalRemaining))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(viewModel.totalRemaining >= 0 ? .green : .red)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    private var activeBudgetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active Budgets")
                .font(.headline)
                .padding(.horizontal, 4)

            ForEach(viewModel.activeBudgets, id: \.budget.id) { progress in
                BudgetProgressCard(progress: progress, viewModel: viewModel)
                    .contextMenu {
                        Button(action: {
                            viewModel.initForEditing(progress.budget)
                            showCreateBudget = true
                        }) {
                            Label("Edit", systemImage: "pencil")
                        }

                        Button(role: .destructive, action: {
                            budgetToDelete = progress.budget
                            showDeleteAlert = true
                        }) {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}

struct ReportsView: View {
    @StateObject private var transactionService = TransactionService()
    @StateObject private var reportService = ReportService()
    @State private var selectedPeriod: ReportPeriod = .currentMonth
    @State private var isGeneratingPDF = false
    @State private var showShareSheet = false
    @State private var pdfURL: URL?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Period Selector
                    periodSelector

                    // Financial Summary
                    if !transactionService.transactions.isEmpty {
                        financialSummarySection
                        categoryBreakdownSection
                        paymentModeSection
                        monthlyTrendSection
                    } else {
                        emptyStateView
                    }
                }
                .padding()
            }
            .navigationTitle("Reports")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        generatePDF()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export")
                                .font(.subheadline)
                        }
                    }
                    .disabled(transactionService.transactions.isEmpty)
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let pdfURL = pdfURL {
                    ShareSheet(items: [pdfURL])
                }
            }
            .overlay {
                if isGeneratingPDF {
                    ProgressView("Generating PDF...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 10)
                }
            }
        }
        .onAppear {
            transactionService.startListening()
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Data Available")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Add transactions to see your financial reports and analytics")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
    }

    private var periodSelector: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(ReportPeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }

    private var financialSummarySection: some View {
        let summary = reportService.generateSummary(
            transactions: transactionService.transactions,
            period: selectedPeriod.dateInterval(reportService: reportService)
        )

        return VStack(alignment: .leading, spacing: 16) {
            Text("Financial Summary")
                .font(.headline)

            VStack(spacing: 12) {
                HStack {
                    Text("Total Income")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formattedAmount(summary.totalIncome))
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }

                Divider()

                HStack {
                    Text("Total Expense")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formattedAmount(summary.totalExpense))
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                }

                Divider()

                HStack {
                    Text("Balance")
                        .font(.headline)
                    Spacer()
                    Text(formattedAmount(summary.balance))
                        .font(.headline)
                        .foregroundColor(summary.balance >= 0 ? .green : .red)
                }

                Divider()

                HStack {
                    Text("Transactions")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(summary.transactionCount)")
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var categoryBreakdownSection: some View {
        let summary = reportService.generateSummary(
            transactions: transactionService.transactions,
            period: selectedPeriod.dateInterval(reportService: reportService)
        )

        return VStack(alignment: .leading, spacing: 16) {
            Text("Category Breakdown")
                .font(.headline)

            if summary.categoryBreakdown.isEmpty {
                Text("No expenses in this period")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 10) {
                    ForEach(summary.categoryBreakdown.prefix(5)) { breakdown in
                        VStack(spacing: 8) {
                            HStack {
                                HStack(spacing: 8) {
                                    if let category = Category.predefinedCategories.first(where: { $0.name == breakdown.category }) {
                                        Image(systemName: category.icon)
                                            .foregroundColor(Color(hex: category.color))
                                            .font(.caption)

                                        Text(breakdown.category)
                                            .font(.subheadline)
                                    }
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(formattedAmount(breakdown.amount))
                                        .font(.subheadline)
                                        .fontWeight(.semibold)

                                    Text("\(Int(breakdown.percentage * 100))%")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }

                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color(.systemGray4))
                                        .frame(height: 6)
                                        .cornerRadius(3)

                                    Rectangle()
                                        .fill(Color.blue)
                                        .frame(
                                            width: geometry.size.width * CGFloat(breakdown.percentage),
                                            height: 6
                                        )
                                        .cornerRadius(3)
                                }
                            }
                            .frame(height: 6)
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var paymentModeSection: some View {
        let summary = reportService.generateSummary(
            transactions: transactionService.transactions,
            period: selectedPeriod.dateInterval(reportService: reportService)
        )

        return VStack(alignment: .leading, spacing: 16) {
            Text("Payment Methods")
                .font(.headline)

            if summary.paymentModeBreakdown.isEmpty {
                Text("No transactions in this period")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 10) {
                    ForEach(summary.paymentModeBreakdown) { breakdown in
                        HStack {
                            Text(breakdown.paymentMode.rawValue)
                                .font(.subheadline)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(formattedAmount(breakdown.amount))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                Text("\(Int(breakdown.percentage * 100))%")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var monthlyTrendSection: some View {
        let trends = reportService.calculateMonthlyTrend(
            transactions: transactionService.transactions,
            months: 6
        )

        return VStack(alignment: .leading, spacing: 16) {
            Text("6-Month Trend")
                .font(.headline)

            VStack(spacing: 10) {
                ForEach(trends) { trend in
                    VStack(spacing: 8) {
                        HStack {
                            Text(formattedMonth(trend.month))
                                .font(.subheadline)
                                .fontWeight(.medium)

                            Spacer()

                            Text(formattedAmount(trend.balance))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(trend.balance >= 0 ? .green : .red)
                        }

                        HStack(spacing: 12) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.down")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                                Text(formattedAmount(trend.income))
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up")
                                    .font(.caption2)
                                    .foregroundColor(.red)
                                Text(formattedAmount(trend.expense))
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private func generatePDF() {
        isGeneratingPDF = true

        Task {
            let transactions = transactionService.transactions
            let period = selectedPeriod.dateInterval(reportService: reportService)

            // Generate summary on main actor
            let summary = reportService.generateSummary(
                transactions: transactions,
                period: period
            )

            // Generate PDF on background
            let url = await Task.detached {
                return PDFGenerator.generateFinancialSummaryPDF(summary: summary)
            }.value

            if let url = url {
                self.pdfURL = url
                self.isGeneratingPDF = false
                self.showShareSheet = true
            } else {
                self.isGeneratingPDF = false
            }
        }
    }

    private func formattedAmount(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }

    private func formattedMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: date)
    }
}

enum ReportPeriod: String, CaseIterable {
    case currentMonth = "This Month"
    case lastMonth = "Last Month"
    case currentYear = "This Year"

    func dateInterval(reportService: ReportService) -> DateInterval {
        switch self {
        case .currentMonth:
            return reportService.getCurrentMonthPeriod()
        case .lastMonth:
            return reportService.getLastMonthPeriod()
        case .currentYear:
            return reportService.getCurrentYearPeriod()
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct SettingsView: View {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        NavigationView {
            List {
                Section("Account") {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.currentUser?.displayName ?? "User")
                                .font(.headline)
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 8)
                    }
                    .padding(.vertical, 8)
                }

                Section("Preferences") {
                    HStack {
                        Image(systemName: "dollarsign.circle")
                        Text("Currency")
                        Spacer()
                        Text("USD")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Image(systemName: "bell")
                        Text("Notifications")
                        Spacer()
                        Toggle("", isOn: .constant(true))
                            .labelsHidden()
                    }

                    HStack {
                        Image(systemName: "moon")
                        Text("Dark Mode")
                        Spacer()
                        Text("System")
                            .foregroundColor(.secondary)
                    }
                }

                Section("Data & Privacy") {
                    HStack {
                        Image(systemName: "icloud")
                        Text("Cloud Sync")
                        Spacer()
                        Toggle("", isOn: .constant(true))
                            .labelsHidden()
                    }

                    HStack {
                        Image(systemName: "arrow.clockwise.icloud")
                        Text("Backup Data")
                    }
                }

                Section("Support") {
                    HStack {
                        Image(systemName: "questionmark.circle")
                        Text("Help & Support")
                    }

                    HStack {
                        Image(systemName: "shield")
                        Text("Privacy Policy")
                    }

                    HStack {
                        Image(systemName: "doc.text")
                        Text("Terms of Service")
                    }

                    HStack {
                        Image(systemName: "info.circle")
                        Text("About")
                        Spacer()
                        Text("Version 1.0")
                            .foregroundColor(.secondary)
                    }
                }

                Section {
                    Button(action: {
                        authViewModel.signOut()
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square")
                                .foregroundColor(.red)
                            Text("Sign Out")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    MainTabView()
}
