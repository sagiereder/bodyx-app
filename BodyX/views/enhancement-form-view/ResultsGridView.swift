//
//  ResultsGridView.swift
//  BodyX
//
//  Created by sagie reder on 10/31/25.
//

import SwiftUI

struct ResultsGridView: View {
    let resultImages: [UIImage]
    @Binding var savingImageIndex: Int?
    let onSave: (UIImage, Int) -> Void

    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            ForEach(Array(resultImages.enumerated()), id: \.offset) { index, image in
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
                        onSave(image, index)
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
}

#Preview {
    ResultsGridView(
        resultImages: [],
        savingImageIndex: .constant(nil),
        onSave: { _, _ in }
    )
}
