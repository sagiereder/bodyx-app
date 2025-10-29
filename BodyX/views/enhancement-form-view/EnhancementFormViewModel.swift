//
//  EnhancementFormViewModel.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI
import PhotosUI

@MainActor
final class EnhancementFormViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var selectedLevel: EnhancementLevel = .medium
    @Published var resultImage: UIImage?
    @Published var isProcessing = false
    @Published var showImagePicker = false
    @Published var showCamera = false
    @Published var error: EnhancementError?
    
    let enhancementType: EnhancementType
    private let enhancementService = EnhancementService()
    private let photoService = PhotoService()
        
    init(enhancementType: EnhancementType) {
        self.enhancementType = enhancementType
    }
        
    func processEnhancement() {
        guard let image = selectedImage else { return }
        
        isProcessing = true
        resultImage = nil
        error = nil
        
        Task {
            do {
                let result = try await enhancementService.enhance(
                    image: image,
                    type: enhancementType,
                    level: selectedLevel
                )
                self.resultImage = result
            } catch let apiError as EnhancementError {
                self.error = apiError
            } catch {
                self.error = .unknown(error.localizedDescription)
            }
            self.isProcessing = false
        }
    }
    
    func saveResult() async throws {
        guard let image = resultImage else {
            throw EnhancementError.noResultToSave
        }
        
        try await photoService.saveToPhotos(image)
    }
    
    func selectImage(from source: ImageSource) {
        switch source {
        case .camera:
            showCamera = true
        case .photoLibrary:
            showImagePicker = true
        }
    }
    
    func clearResult() {
        resultImage = nil
        error = nil
    }
}
