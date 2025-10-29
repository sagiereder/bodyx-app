//
//  EnhancementCard.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI

struct EnhancementCard: View {
    let type: EnhancementType
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.system(size: 44))
                .foregroundColor(.blue)
                .frame(width: 100, height: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(type.rawValue)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(type.subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
                   RoundedRectangle(cornerRadius: 16)
                       .fill(Color(.secondarySystemGroupedBackground))
                       .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
               )
               .overlay(
                   RoundedRectangle(cornerRadius: 16)
                       .strokeBorder(Color(.separator).opacity(0.3), lineWidth: 0.5)
               )
    }
}

#Preview {
    EnhancementCard(type: .abs)
}
