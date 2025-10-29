//
//  EnhancementLevelSection.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//


import SwiftUI

struct EnhancementLevelSection: View {
    @Binding var selectedLevel: EnhancementLevel
    
    var body: some View {
        VStack(spacing: 16) {
            SectionHeader(title: "Enhancement Level")
            
            VStack(spacing: 12) {
                ForEach(EnhancementLevel.allCases) { level in
                    EnhancementLevelOption(
                        level: level,
                        isSelected: selectedLevel == level
                    )
                    .onTapGesture {
                        selectedLevel = level
                    }
                }
            }
        }
    }
}

#Preview {
    VStack {
        EnhancementLevelSection(selectedLevel: .constant(.medium))
            .padding()
    }
}
