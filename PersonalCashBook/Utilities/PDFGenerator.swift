//
//  PDFGenerator.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import PDFKit
import SwiftUI

class PDFGenerator {

    // MARK: - Generate Financial Summary PDF

    static func generateFinancialSummaryPDF(summary: FinancialSummary) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "PersonalCashBook",
            kCGPDFContextAuthor: "PersonalCashBook App",
            kCGPDFContextTitle: "Financial Summary Report"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { (context) in
            context.beginPage()

            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)

            // Title
            yPosition = drawText(
                text: "Financial Summary Report",
                fontSize: 24,
                bold: true,
                x: margin,
                y: yPosition,
                width: contentWidth,
                alignment: .center
            )

            yPosition += 10

            // Period
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            let periodText = "\(dateFormatter.string(from: summary.period.start)) - \(dateFormatter.string(from: summary.period.end))"
            yPosition = drawText(
                text: periodText,
                fontSize: 14,
                bold: false,
                x: margin,
                y: yPosition,
                width: contentWidth,
                alignment: .center,
                color: .gray
            )

            yPosition += 30

            // Summary Statistics
            yPosition = drawSectionHeader(title: "Summary", x: margin, y: yPosition, width: contentWidth)
            yPosition += 10

            let currencyFormatter = NumberFormatter()
            currencyFormatter.numberStyle = .currency
            currencyFormatter.currencyCode = "USD"

            yPosition = drawKeyValue(
                key: "Total Income",
                value: currencyFormatter.string(from: summary.totalIncome as NSDecimalNumber) ?? "$0.00",
                x: margin,
                y: yPosition,
                width: contentWidth,
                valueColor: .systemGreen
            )

            yPosition = drawKeyValue(
                key: "Total Expense",
                value: currencyFormatter.string(from: summary.totalExpense as NSDecimalNumber) ?? "$0.00",
                x: margin,
                y: yPosition,
                width: contentWidth,
                valueColor: .systemRed
            )

            yPosition = drawKeyValue(
                key: "Balance",
                value: currencyFormatter.string(from: summary.balance as NSDecimalNumber) ?? "$0.00",
                x: margin,
                y: yPosition,
                width: contentWidth,
                valueColor: summary.balance >= 0 ? .systemGreen : .systemRed
            )

            yPosition = drawKeyValue(
                key: "Transaction Count",
                value: "\(summary.transactionCount)",
                x: margin,
                y: yPosition,
                width: contentWidth
            )

            yPosition += 20

            // Category Breakdown
            if !summary.categoryBreakdown.isEmpty {
                yPosition = drawSectionHeader(title: "Category Breakdown", x: margin, y: yPosition, width: contentWidth)
                yPosition += 10

                let percentFormatter = NumberFormatter()
                percentFormatter.numberStyle = .percent
                percentFormatter.maximumFractionDigits = 1

                for breakdown in summary.categoryBreakdown.prefix(10) {
                    let amountStr = currencyFormatter.string(from: breakdown.amount as NSDecimalNumber) ?? "$0.00"
                    let percentStr = percentFormatter.string(from: NSNumber(value: breakdown.percentage)) ?? "0%"

                    yPosition = drawKeyValue(
                        key: breakdown.category,
                        value: "\(amountStr) (\(percentStr))",
                        x: margin,
                        y: yPosition,
                        width: contentWidth,
                        fontSize: 12
                    )

                    // Check if we need a new page
                    if yPosition > pageHeight - 100 {
                        context.beginPage()
                        yPosition = 50
                    }
                }
            }

            yPosition += 20

            // Payment Mode Breakdown
            if !summary.paymentModeBreakdown.isEmpty {
                // Check if we need a new page
                if yPosition > pageHeight - 200 {
                    context.beginPage()
                    yPosition = 50
                }

                yPosition = drawSectionHeader(title: "Payment Mode Breakdown", x: margin, y: yPosition, width: contentWidth)
                yPosition += 10

                let percentFormatter = NumberFormatter()
                percentFormatter.numberStyle = .percent
                percentFormatter.maximumFractionDigits = 1

                for breakdown in summary.paymentModeBreakdown {
                    let amountStr = currencyFormatter.string(from: breakdown.amount as NSDecimalNumber) ?? "$0.00"
                    let percentStr = percentFormatter.string(from: NSNumber(value: breakdown.percentage)) ?? "0%"

                    yPosition = drawKeyValue(
                        key: breakdown.paymentMode.rawValue,
                        value: "\(amountStr) (\(percentStr))",
                        x: margin,
                        y: yPosition,
                        width: contentWidth,
                        fontSize: 12
                    )
                }
            }

            // Footer
            let footerY = pageHeight - 30
            _ = drawText(
                text: "Generated on \(dateFormatter.string(from: Date()))",
                fontSize: 10,
                bold: false,
                x: margin,
                y: footerY,
                width: contentWidth,
                alignment: .center,
                color: .gray
            )
        }

        // Save to temporary directory
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("FinancialReport_\(Date().timeIntervalSince1970).pdf")

        do {
            try data.write(to: tempURL)
            return tempURL
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }

    // MARK: - Generate Transaction List PDF

    static func generateTransactionListPDF(transactions: [Transaction], title: String = "Transaction Report") -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "PersonalCashBook",
            kCGPDFContextAuthor: "PersonalCashBook App",
            kCGPDFContextTitle: title
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { (context) in
            context.beginPage()

            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)

            // Title
            yPosition = drawText(
                text: title,
                fontSize: 24,
                bold: true,
                x: margin,
                y: yPosition,
                width: contentWidth,
                alignment: .center
            )

            yPosition += 30

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium

            let currencyFormatter = NumberFormatter()
            currencyFormatter.numberStyle = .currency
            currencyFormatter.currencyCode = "USD"

            // Transaction list
            for transaction in transactions {
                // Check if we need a new page
                if yPosition > pageHeight - 150 {
                    context.beginPage()
                    yPosition = 50
                }

                // Date
                yPosition = drawText(
                    text: dateFormatter.string(from: transaction.date),
                    fontSize: 10,
                    bold: false,
                    x: margin,
                    y: yPosition,
                    width: contentWidth,
                    color: .gray
                )

                // Description/Note
                let displayText = transaction.note ?? transaction.category
                yPosition = drawText(
                    text: displayText,
                    fontSize: 14,
                    bold: true,
                    x: margin,
                    y: yPosition,
                    width: contentWidth
                )

                // Category and Payment Mode
                let details = "\(transaction.category) • \(transaction.paymentMode.rawValue)"
                yPosition = drawText(
                    text: details,
                    fontSize: 12,
                    bold: false,
                    x: margin,
                    y: yPosition,
                    width: contentWidth,
                    color: .gray
                )

                // Amount
                let amountStr = currencyFormatter.string(from: transaction.amount as NSDecimalNumber) ?? "$0.00"
                let amountColor = transaction.type == .income ? UIColor.systemGreen : UIColor.systemRed
                yPosition = drawText(
                    text: amountStr,
                    fontSize: 16,
                    bold: true,
                    x: margin,
                    y: yPosition,
                    width: contentWidth,
                    alignment: .right,
                    color: amountColor
                )

                yPosition += 15

                // Separator line
                drawLine(x1: margin, y1: yPosition, x2: pageWidth - margin, y2: yPosition)
                yPosition += 15
            }

            // Footer
            let footerY = pageHeight - 30
            _ = drawText(
                text: "Generated on \(dateFormatter.string(from: Date()))",
                fontSize: 10,
                bold: false,
                x: margin,
                y: footerY,
                width: contentWidth,
                alignment: .center,
                color: .gray
            )
        }

        // Save to temporary directory
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("TransactionReport_\(Date().timeIntervalSince1970).pdf")

        do {
            try data.write(to: tempURL)
            return tempURL
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }

    // MARK: - Helper Drawing Functions

    @discardableResult
    private static func drawText(
        text: String,
        fontSize: CGFloat,
        bold: Bool,
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        alignment: NSTextAlignment = .left,
        color: UIColor = .black
    ) -> CGFloat {
        let font = bold ? UIFont.boldSystemFont(ofSize: fontSize) : UIFont.systemFont(ofSize: fontSize)

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = alignment

        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraphStyle,
            .foregroundColor: color
        ]

        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textRect = CGRect(x: x, y: y, width: width, height: CGFloat.greatestFiniteMagnitude)
        let boundingRect = attributedString.boundingRect(with: textRect.size, options: [.usesLineFragmentOrigin], context: nil)

        attributedString.draw(in: CGRect(x: x, y: y, width: width, height: boundingRect.height))

        return y + boundingRect.height + 5
    }

    @discardableResult
    private static func drawSectionHeader(title: String, x: CGFloat, y: CGFloat, width: CGFloat) -> CGFloat {
        let yPos = drawText(
            text: title,
            fontSize: 18,
            bold: true,
            x: x,
            y: y,
            width: width
        )

        drawLine(x1: x, y1: yPos, x2: x + width, y2: yPos)

        return yPos + 5
    }

    @discardableResult
    private static func drawKeyValue(
        key: String,
        value: String,
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        fontSize: CGFloat = 14,
        valueColor: UIColor = .black
    ) -> CGFloat {
        let font = UIFont.systemFont(ofSize: fontSize)
        let boldFont = UIFont.boldSystemFont(ofSize: fontSize)

        let keyAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.black
        ]

        let valueAttributes: [NSAttributedString.Key: Any] = [
            .font: boldFont,
            .foregroundColor: valueColor
        ]

        let keyString = NSAttributedString(string: key, attributes: keyAttributes)
        let valueString = NSAttributedString(string: value, attributes: valueAttributes)

        keyString.draw(at: CGPoint(x: x, y: y))

        let valueSize = valueString.size()
        valueString.draw(at: CGPoint(x: x + width - valueSize.width, y: y))

        return y + max(keyString.size().height, valueSize.height) + 8
    }

    private static func drawLine(x1: CGFloat, y1: CGFloat, x2: CGFloat, y2: CGFloat, color: UIColor = .gray) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x1, y: y1))
        path.addLine(to: CGPoint(x: x2, y: y2))
        color.setStroke()
        path.lineWidth = 0.5
        path.stroke()
    }
}
