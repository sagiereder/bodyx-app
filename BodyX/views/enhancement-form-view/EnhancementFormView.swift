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
    
    @State private var isSaving = false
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
                        
                        if let result = viewModel.resultImage {
                            VStack(spacing: 16) {
                                SectionHeader(title: "Result")
                                
                                Image(uiImage: result)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 300)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.green, lineWidth: 2)
                                    )
                                    .shadow(color: Color.green.opacity(0.3), radius: 8, x: 0, y: 4)
                                
                                Button {
                                    saveToPhotos()
                                } label: {
                                    HStack(spacing: 8) {
                                        if isSaving {
                                            ProgressView()
                                                .progressViewStyle(
                                                    CircularProgressViewStyle(tint: .blue)
                                                )
                                                .scaleEffect(0.8)
                                        } else {
                                            Label("Save to Photos", systemImage: "square.and.arrow.down")
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(SecondaryButtonStyle())
                                .disabled(isSaving)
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
                Text(error.localizedDescription ?? "An unknown error occurred")
            }
            .alert("Saved", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Image saved to Photos successfully")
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
        
        
    private func saveToPhotos() {
        isSaving = true
        
        Task {
            do {
                try await viewModel.saveResult()
                await MainActor.run {
                    isSaving = false
                    showSaveSuccess = true
                }
            } catch {
                await MainActor.run {
                    isSaving = false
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
