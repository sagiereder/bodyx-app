//
//  CreateView.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI

struct CreateView: View {
    @State private var selectedEnhancement: EnhancementType?
        
    private let columns = [
        GridItem(.flexible(), spacing: 16),
    ]
    
    private var showSelectedEnhancement: Binding<Bool> {
        .init(get: { selectedEnhancement != nil }, set: { _ in selectedEnhancement = nil })
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(EnhancementType.allCases) { type in
                        EnhancementCard(type: type)
                            .onTapGesture {
                                selectedEnhancement = type
                            }
                    }
                }
                .padding()
            }
            .navigationTitle("Create Enhancement")
            .sheet(isPresented: showSelectedEnhancement) {
                if let enhancement = selectedEnhancement {
                    EnhancementFormView(enhancementType: enhancement)
                }
            }
        }
    }
}

#Preview {
    CreateView()
}
