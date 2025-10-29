//
//  EnhancementFormView.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI

struct EnhancementFormView: View {
    @StateObject private var viewModel: EnhancementFormViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var savingImageIndex: Int?
    @State private var showSaveSuccess = false
    
    init(enhancementType: EnhancementType) {
        _viewModel = StateObject(
            wrappedValue: EnhancementFormViewModel(enhancementType: enhancementType)
        )
    }
    
    var body: some View {
        NavigationView {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 24) {
                        ImageSelectionSection(viewModel: viewModel)
                        
                        if viewModel.selectedImage != nil {
                            EnhancementLevelSection(
                                selectedLevel: $viewModel.selectedLevel
                            )
                            processButton
                        }
                        
                        if !viewModel.resultImages.isEmpty {
                            VStack(spacing: 16) {
                                SectionHeader(title: "Results")
                                
                                resultsGrid
                            }
                            .id(Constants.resultSectionID)
                            .onAppear {
                                withAnimation {
                                    proxy.scrollTo(Constants.resultSectionID)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(viewModel.enhancementType.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $viewModel.showImagePicker) {
                ImagePicker(
                    image: $viewModel.selectedImage,
                    sourceType: .photoLibrary
                )
            }
            .sheet(isPresented: $viewModel.showCamera) {
                ImagePicker(
                    image: $viewModel.selectedImage,
                    sourceType: .camera
                )
            }
            .alert(
                "Error",
                isPresented: .constant(viewModel.error != nil),
                presenting: viewModel.error
            ) { _ in
                Button("OK", role: .cancel) {
                    viewModel.error = nil
                }
            } message: { error in
                Text(error.localizedDescription)
            }
            .alert("Saved", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Image saved to Photos successfully")
            }
        }
    }
    
    private var resultsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            ForEach(Array(viewModel.resultImages.enumerated()), id: \.offset) { index, image in
                VStack(spacing: 8) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.green, lineWidth: 2)
                        )
                        .shadow(color: Color.green.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Button {
                        saveToPhotos(image: image, index: index)
                    } label: {
                        HStack(spacing: 6) {
                            if savingImageIndex == index {
                                ProgressView()
                                    .progressViewStyle(
                                        CircularProgressViewStyle(tint: .blue)
                                    )
                                    .scaleEffect(0.7)
                            } else {
                                Image(systemName: "square.and.arrow.down")
                                    .font(.system(size: 14))
                                Text("Save")
                                    .font(.system(size: 14, weight: .medium))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(savingImageIndex != nil)
                }
            }
        }
    }
        
    private var processButton: some View {
        Button {
            viewModel.processEnhancement()
        } label: {
            HStack(spacing: 8) {
                if viewModel.isProcessing {
                    ProgressView()
                        .progressViewStyle(
                            CircularProgressViewStyle(tint: .white)
                        )
                        .scaleEffect(0.8)
                }
                Text(viewModel.isProcessing ? "Processing..." : "Apply Enhancement")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
        }
        .background(isProcessButtonDisabled ? Color.gray : Color.blue)
        .foregroundColor(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .disabled(isProcessButtonDisabled)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isProcessing)
    }
    
    private var isProcessButtonDisabled: Bool {
        viewModel.selectedImage == nil || viewModel.isProcessing
    }
        
        
    private func saveToPhotos(image: UIImage, index: Int) {
        savingImageIndex = index
        
        Task {
            do {
                try await viewModel.saveResult(image)
                await MainActor.run {
                    savingImageIndex = nil
                    showSaveSuccess = true
                }
            } catch {
                await MainActor.run {
                    savingImageIndex = nil
                    viewModel.error = .photoSaveFailed
                }
            }
        }
    }
}

private enum Constants {
    static let resultSectionID = "resultSection"
}


#Preview {
    EnhancementFormView(enhancementType: .abs)
}
