//
//  SecondOfferPaywallView.swift
//  BodyX
//
//  Created by Sagie Reder on 12/2/24.
//

import SwiftUI
import RevenueCat
import StoreKit

struct ConfettiView: View {
    @State private var isActive = false
    let colors: [Color] = [.red, .blue, .green, .yellow, .pink, .purple]
    
    var body: some View {
        ZStack {
            ForEach(0..<30) { index in
                ConfettiPiece(
                    color: colors[index % colors.count],
                    isActive: $isActive
                )
            }
        }
        .frame(width: 200, height: 200)
        .onAppear {
            isActive = true
        }
    }
}

struct ConfettiPiece: View {
    let color: Color
    @Binding var isActive: Bool
    @State private var offsetX: CGFloat = 0
    @State private var offsetY: CGFloat = 0
    @State private var rotation = 0.0
    @State private var opacity: Double = 0  // Start invisible
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
            .offset(x: offsetX, y: offsetY)
            .rotationEffect(.degrees(rotation))
            .opacity(opacity)  // Use separate opacity state
            .onAppear {
                let angle = Double.random(in: 0...2 * .pi)
                let radius = Double.random(in: 40...80)
                
                withAnimation(
                    Animation.spring(response: 0.6, dampingFraction: 0.7)
                        .delay(Double.random(in: 0...0.3))
                ) {
                    offsetX = CGFloat(radius * cos(angle))
                    offsetY = CGFloat(radius * sin(angle))
                    rotation = Double.random(in: 0...360)
                    opacity = 1  // Fade in
                }
                
                // Fade out after a delay
                withAnimation(
                    Animation.easeOut(duration: 0.75)
                        .delay(2.9)
                ) {
                    opacity = 0
                }
            }
    }
}

struct AnimatedGiftView: View {
    @State private var giftOffset: CGFloat = -200
    @State private var giftScale: CGFloat = 0.5
    @State private var showConfetti = false
    
    var body: some View {
        ZStack {
            // Confetti layer
            if showConfetti {
                ConfettiView()
                    .zIndex(2)
            }
            
            // Gift icon
            Image(systemName: "gift.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
                .offset(y: giftOffset)
                .scaleEffect(giftScale)
        }
        .onAppear {
            // Animate gift dropping in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                giftOffset = 0
                giftScale = 1.0
            }
            
            // Delay confetti until gift arrives
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                showConfetti = true
            }
        }
    }
}

struct FeatureList: View {
    var body: some View {
        VStack(spacing: 12) {
            FeatureRow(icon: "✨", text: "Unlimted photo edits with AI")
            FeatureRow(icon: "📊", text: "Improve your confidence")
            FeatureRow(icon: "🎯", text: "Preview your goals and get motivated")
            FeatureRow(icon: "⏳", text: "Get results instantly")
        }
        .padding(.horizontal)
        .padding(.bottom, 12)
    }
}

struct FreeTrialPaywallView: View {
    @ObservedObject var userViewModel = UserViewModel.shared
    var offering: Offering? {
        userViewModel.offerings?.offering(identifier: "trial")
    }
    
    @State private var isPurchasing: Bool = false
    @State private var error: NSError?
    @State private var displayError: Bool = false
    
    private var weeklyPackage: Package? {
        offering?.availablePackages.first { package in
            package.storeProduct.subscriptionPeriod?.unit == .week
        }
    }
    
    var content: some View {
        ZStack {
            VStack(spacing: 12) {
                // Header
                VStack(spacing: 12) {
                    Text("Special Offer")
                        .font(.largeTitle)
                        .bold()
                    
                    Text("Try BodyX Free for 7 Days")
                        .font(.title2)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                // Gift Icon
                AnimatedGiftView()
                    .padding(.vertical, 10)
                
                // Features
                FeatureList()
                
                
                // Pricing and Subscribe Button
                if let package = weeklyPackage {
                    VStack(spacing: 12) {
                        Text("Then only \(package.localizedPriceString)/week")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        Button {
                            Task {
                                await purchase(package: package)
                            }
                        } label: {
                            Text("Start 7-Day Free Trial")
                                .font(.headline)
                                .bold()
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                        .padding(.horizontal, 24)
                        
                        Text("Cancel anytime. No commitment required.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 12)
                }
                
                PaywallFooter()
            }
            
            // Loading overlay
            if isPurchasing {
                Color.black.opacity(0.5)
                    .edgesIgnoringSafeArea(.all)
                    .overlay(
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                    )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    var body: some View {
        NavigationView {
            if (offering != nil) {
                content
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .colorScheme(.dark)
        .alert(
            isPresented: $displayError,
            error: error,
            actions: { _ in
                Button(role: .cancel,
                       action: { displayError = false },
                       label: { Text("OK") })
            },
            message: { Text($0.recoverySuggestion ?? "Please try again") }
        )
    }
    
    private func purchase(package: Package) async {
        isPurchasing = true
        do {
            let result = try await Purchases.shared.purchase(package: package)
            isPurchasing = false
            if !result.userCancelled {
                AnalyticsService.shared.logEvent(name: "start_trial", parameters: [
                    "planType": package.storeProduct.subscriptionPeriod?.unit.debugDescription ?? ""
                ])
            }
        } catch {
            isPurchasing = false
            self.error = error as NSError
            displayError = true
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Text(icon)
                .font(.title2)
            Text(text)
                .font(.body)
            Spacer()
        }
    }
}

 struct PaywallFooter: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                Link("Terms", destination: URL(string: "https://getcalorieai.com/terms-of-service")!)
                    .foregroundColor(.blue)
                    .underline()
                
                Link("Privacy", destination: URL(string: "https://getcalorieai.com/privacy-policy")!)
                    .foregroundColor(.blue)
                    .underline()
                
                
                Button(action: {
                    Task {
                        try? await Purchases.shared.restorePurchases()
                    }
                }) {
                    Text("Restore")
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .font(.footnote)
    }
}

extension NSError: @retroactive LocalizedError {
    public var errorDescription: String? {
        return self.localizedDescription
    }
}

#Preview {
    FreeTrialPaywallView()
        .task {
            await UserViewModel.shared.loadOfferings()
        }
}
