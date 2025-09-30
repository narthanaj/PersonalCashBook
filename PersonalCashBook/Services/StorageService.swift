//
//  StorageService.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseStorage
import UIKit

enum StorageError: LocalizedError {
    case notAuthenticated
    case invalidImage
    case uploadFailed(String)
    case downloadFailed(String)
    case deleteFailed(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to upload images"
        case .invalidImage:
            return "Invalid image data"
        case .uploadFailed(let message):
            return "Upload failed: \(message)"
        case .downloadFailed(let message):
            return "Download failed: \(message)"
        case .deleteFailed(let message):
            return "Delete failed: \(message)"
        }
    }
}

@MainActor
class StorageService: ObservableObject {
    private let storage = Storage.storage()

    // MARK: - Upload Receipt Image

    func uploadReceiptImage(_ image: UIImage, transactionId: String) async throws -> String {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw StorageError.notAuthenticated
        }

        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw StorageError.invalidImage
        }

        let fileName = "\(UUID().uuidString).jpg"
        let path = "users/\(userId)/receipts/\(transactionId)/\(fileName)"
        let storageRef = storage.reference().child(path)

        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        do {
            _ = try await storageRef.putDataAsync(imageData, metadata: metadata)
            let downloadURL = try await storageRef.downloadURL()
            return downloadURL.absoluteString
        } catch {
            throw StorageError.uploadFailed(error.localizedDescription)
        }
    }

    // MARK: - Download Receipt Image

    func downloadReceiptImage(from urlString: String) async throws -> UIImage {
        guard let url = URL(string: urlString) else {
            throw StorageError.downloadFailed("Invalid URL")
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data) else {
                throw StorageError.downloadFailed("Failed to create image from data")
            }
            return image
        } catch {
            throw StorageError.downloadFailed(error.localizedDescription)
        }
    }

    // MARK: - Delete Receipt Image

    func deleteReceiptImage(urlString: String) async throws {
        guard Auth.auth().currentUser?.uid != nil else {
            throw StorageError.notAuthenticated
        }

        do {
            let storageRef = storage.reference(forURL: urlString)
            try await storageRef.delete()
        } catch {
            throw StorageError.deleteFailed(error.localizedDescription)
        }
    }

    // MARK: - Helper Methods

    func compressImage(_ image: UIImage, maxSizeKB: Int = 500) -> UIImage? {
        var compression: CGFloat = 1.0
        var imageData = image.jpegData(compressionQuality: compression)

        while let data = imageData, data.count > maxSizeKB * 1024 && compression > 0.1 {
            compression -= 0.1
            imageData = image.jpegData(compressionQuality: compression)
        }

        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }
}
