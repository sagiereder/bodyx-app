//
//  PaywallSkeletonView.swift
//  BodyX
//
//  Created by Sagie Reder on 12/4/24.
//

import SwiftUI

struct SkeletonShape: View {
    @State private var startPoint: UnitPoint = UnitPoint(x: -1.8, y: 0)
    @State private var endPoint: UnitPoint = UnitPoint(x: 0, y: 0)
    @Environment(\.colorScheme) private var colorScheme
    
    private var strokeColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    private var gradientColors: [Color] {
        [
            strokeColor.opacity(0.2),
            strokeColor.opacity(0.4),
            strokeColor.opacity(0.2)
        ]
    }
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: gradientColors),
                    startPoint: startPoint,
                    endPoint: endPoint
                )
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    startPoint = UnitPoint(x: 1, y: 0)
                    endPoint = UnitPoint(x: 2.8, y: 0)
                }
            }
    }
}

struct PaywallSkeletonView: View {
    var body: some View {
        VStack(spacing: 24) {
            // App Icon Skeleton
            SkeletonShape()
                .frame(width: 100, height: 100)
                .cornerRadius(22)
                .padding(.top, 55)
            
            // Title Skeletons
            VStack(spacing: 8) {
                SkeletonShape()
                    .frame(width: 280, height: 35)
                    .cornerRadius(8)
                
                SkeletonShape()
                    .frame(width: 220, height: 35)
                    .cornerRadius(8)
            }
            
            // Price Skeleton
            SkeletonShape()
                .frame(width: 160, height: 24)
                .cornerRadius(8)
                .padding(.top, 8)
            
            Spacer()
            
            // Subscription Options Skeletons
            VStack(spacing: 12) {
                // Annual Option
                SkeletonShape()
                    .frame(height: 80)
                    .cornerRadius(12)
                
                // Monthly Option
                SkeletonShape()
                    .frame(height: 80)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            // Purchase Button Skeleton
            SkeletonShape()
                .frame(height: 50)
                .cornerRadius(16)
                .padding(.horizontal, 24)
            
            // Footer Skeleton
            HStack(spacing: 20) {
                ForEach(0..<3, id: \.self) { _ in
                    SkeletonShape()
                        .frame(width: 60, height: 16)
                        .cornerRadius(4)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension View {
    func skeletonModifier() -> some View {
        self
            .redacted(reason: .placeholder)
            .opacity(0.3)
            .animation(.easeInOut(duration: 1).repeatForever(), value: true)
    }
}

#Preview {
    PaywallSkeletonView()
}
