//
//  ImageSelectionSection.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.

import SwiftUI

struct ImageSelectionSection: View {
    @ObservedObject var viewModel: EnhancementFormViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            SectionHeader(title: "Upload Photo")
            
            if let image = viewModel.selectedImage {
                SelectedImageView(image: image)
            } else {
                ImagePlaceholderView()
            }
            
            ImageSourceButtons(viewModel: viewModel)
        }
    }
}

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct SelectedImageView: View {
    let image: UIImage
    
    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(maxHeight: 300)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

private struct ImagePlaceholderView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray6))
            .frame(height: 200)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("No image selected")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            )
    }
}

private struct ImageSourceButtons: View {
    @ObservedObject var viewModel: EnhancementFormViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.selectImage(from: .camera)
            } label: {
                Label("Camera", systemImage: "camera.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
            
            Button {
                viewModel.selectImage(from: .photoLibrary)
            } label: {
                Label("Gallery", systemImage: "photo.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }
}

#Preview {
    ImageSelectionSection(
        viewModel: EnhancementFormViewModel(enhancementType: .abs)
    )
    .padding()
}
