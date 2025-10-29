//
//  OnboardingStep1View.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI

struct OnboardingStep1View: View {
    let bottomPadding: CGFloat = 15
    
    var body: some View {
        ZStack {
            GeometryReader {
                geometry in
                let height = geometry.size.height
                let width = geometry.size.width
                
                Image(systemName: "photo.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width, height: height - bottomPadding)
                    .clipped()
                    .padding(.bottom, bottomPadding)
            }
        }
    }
}

#Preview {
    OnboardingStep1View()
}
