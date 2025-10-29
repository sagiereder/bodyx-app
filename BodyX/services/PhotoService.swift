//
//  PhotoServiceProtocol.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import UIKit
import Photos

final class PhotoService {
    func saveToPhotos(_ image: UIImage) async throws {
        let status = await requestPhotoLibraryAccess()
        
        guard status == .authorized || status == .limited else {
            throw PhotoServiceError.accessDenied
        }
        
        try await performSave(image)
    }
    
    private func requestPhotoLibraryAccess() async -> PHAuthorizationStatus {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
    
    private func performSave(_ image: UIImage) async throws {
        try await withCheckedThrowingContinuation { continuation in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(
                        throwing: error ?? PhotoServiceError.saveFailed
                    )
                }
            }
        }
    }
}

enum PhotoServiceError: LocalizedError {
    case accessDenied
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Photo library access denied. Please enable access in Settings."
        case .saveFailed:
            return "Failed to save photo to library"
        }
    }
}
