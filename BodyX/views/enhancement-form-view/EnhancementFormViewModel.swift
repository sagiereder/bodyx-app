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
    @Published var resultImages: [UIImage] = []
    @Published var isProcessing = false
    @Published var showImagePicker = false
    @Published var showCamera = false
    @Published var error: EnhancementError?
    
    let enhancementType: EnhancementType
    private let enhancementService = EnhancementService()
    private let photoService = PhotoService()
    
    private let numberOfResults = 2
        
    init(enhancementType: EnhancementType) {
        self.enhancementType = enhancementType
    }
        
    func processEnhancement() {
        guard let image = selectedImage else { return }
        
        isProcessing = true
        resultImages = []
        error = nil
        
        Task {
            do {
                try await withThrowingTaskGroup(of: UIImage.self) { group in
                    for _ in 0..<numberOfResults {
                        group.addTask {
                            try await self.enhancementService.enhance(
                                image: image,
                                type: self.enhancementType,
                                level: self.selectedLevel
                            )
                        }
                    }
                    
                    for try await result in group {
                        self.resultImages.append(result)
                    }
                }
            } catch let apiError as EnhancementError {
                self.error = apiError
            } catch {
                self.error = .unknown(error.localizedDescription)
            }
            self.isProcessing = false
        }
    }
    
    func saveResult(_ image: UIImage) async throws {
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
        resultImages = []
        error = nil
    }
}
