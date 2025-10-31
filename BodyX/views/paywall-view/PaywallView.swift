//
//  PaywallView.swift
//  BodyX
//
//  Created by Sagie Reder on 10/11/24.
//

import SwiftUI
import RevenueCat

// MARK: - Subscription Button View
struct SubscriptionButton: View {
    let package: Package
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    private var strokeColor: Color {
        colorScheme == .dark ? Color.white : Color.black
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                // Selection circle
                Circle()
                    .stroke(strokeColor, lineWidth: 1)
                    .background(
                        Circle()
                            .fill(isSelected ? strokeColor : Color.clear)
                            .padding(4)
                    )
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading) {
                    Text(package.storeProduct.subscriptionPeriod?.unit == .week ? "Weekly" : "Monthly")
                        .font(.headline)
                    
                    if package.storeProduct.subscriptionPeriod?.unit == .week {
                        Text("\(package.localizedPriceString)/wk")
                    } else {
                        Text("\(package.localizedPriceString)/mo")
                    }
                }
                
                Spacer()
            }
            .padding()
            .background(isSelected ? strokeColor.opacity(0.1) : Color.clear)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(strokeColor.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}


// MARK: - Standard Pricing Content View
struct StandardPricingContent: View {
    let offering: Offering
    let selectedPackage: Package?
    let onPackageSelect: (Package) -> Void
    let onPurchase: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    private var strokeColor: Color {
        colorScheme == .dark ? Color.white : Color.black
    }
    
    let absPhoto: UIImage? = UIImage(named: "abs")
    
    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                if let absPhoto = absPhoto {
                    Image(uiImage: absPhoto)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 400, height: 220)
                        .cornerRadius(22)
                        .padding(.top, 25)
                }
                // Title
                Text("Get Unlimited Access")
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
                
                FeatureList()
                
                // Subscription Options
                VStack(spacing: 12) {
                    // Annual Option
                    if let weekly = offering.weekly {
                        SubscriptionButton(
                            package: weekly,
                            isSelected: selectedPackage?.identifier == weekly.identifier
                        ) {
                            onPackageSelect(weekly)
                        }
                    }
                    
                    // Monthly Option
                    if let monthly = offering.monthly {
                        SubscriptionButton(
                            package: monthly,
                            isSelected: selectedPackage?.identifier == monthly.identifier
                        ) {
                            onPackageSelect(monthly)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Purchase Button
                Button(action: onPurchase) {
                    Text("Subscribe")
                        .font(.headline)
                        .bold()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .disabled(selectedPackage == nil)
                
                // Footer
                PaywallFooter()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Main View
struct StandardPricingView: View {
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject var userViewModel = UserViewModel.shared
    var offering: Offering? {
        userViewModel.offerings?.offering(identifier: "default")
    }
    private var strokeColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    @Binding var isPurchasing: Bool
    @State private var selectedPackage: Package?
    @State private var error: NSError?
    @State private var displayError: Bool = false
    
    var body: some View {
        NavigationView {
            if let offering = offering {
                StandardPricingContent(
                    offering: offering,
                    selectedPackage: selectedPackage,
                    onPackageSelect: { package in
                        selectedPackage = package
                    },
                    onPurchase: {
                        if let package = selectedPackage {
                            Task {
                                await purchase(package: package)
                            }
                        }
                    }
                )
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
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
        .onChange(of: offering, initial: true) {
            if selectedPackage == nil {
                selectedPackage = offering?.weekly
            }
        }
    }
    
    private func purchase(package: Package) async {
        isPurchasing = true
        do {
            let result = try await Purchases.shared.purchase(package: package)
            isPurchasing = false
            if !result.userCancelled {
                AnalyticsService.shared.logEvent(name: "subscribe", parameters: [
                    "planType": package.storeProduct.subscriptionPeriod?.unit.debugDescription ?? "month"
                ])
            }
        } catch {
            isPurchasing = false
            self.error = error as NSError
            displayError = true
        }
    }
}

struct PaywallView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var showTrialOffer = false

    // MARK: - View Model Properties
    @ObservedObject private var userViewModel = UserViewModel.shared
    private var offering: Offering? {
        userViewModel.offerings?.offering(identifier: "default")
    }
    
    @State private var showXmarkButton = false
    @State private var isPurchasing = false
    @State private var selectedPackage: Package?
    @State private var error: NSError?
    @State private var displayError: Bool = false
    
    private var strokeColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    private let xmarkFlag = "delay_showing_xmark"
    
    private var shouldShowXmarkButton: Bool {
        let shouldDelay =  AnalyticsService.shared.isFeatureEnabled(key: xmarkFlag)
        return !shouldDelay || (shouldDelay && showXmarkButton)
    }
    
    private func getXmarkButtonDelay() -> Double {
        guard let flagData = AnalyticsService.shared.getFeatureData(key: xmarkFlag) as? [String: Any] else {
            return 0
        }
        guard let delay = flagData["delay"] as? Double else {
            return 0
        }

        return delay
    }
    
    var body: some View {
        VStack {
            if userViewModel.isLoadingOfferings {
                PaywallSkeletonView()
                    .skeletonModifier()
            } else {
                if (!showTrialOffer) {
                    HStack {
                        Spacer()
                        if (shouldShowXmarkButton) {
                            Button(action: {
                                // Show trial offer instead of dismissing
                                showTrialOffer = true
                            }) {
                                Image(systemName: "xmark")
                                    .foregroundColor(strokeColor)
                                    .font(.headline)
                            }
                        }
                    }.padding([.horizontal, .top], 8)
                     .frame(minHeight: 32)
                    StandardPricingView(isPurchasing: $isPurchasing)
                } else {
                    FreeTrialPaywallView()
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + getXmarkButtonDelay()) {
                showXmarkButton = true
            }
        }
        .overlay {
            if isPurchasing {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .overlay(
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: strokeColor))
                            .scaleEffect(1.5)
                    )
            }
        }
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
        .onChange(of: offering, initial: true) {
            if selectedPackage == nil {
                selectedPackage = offering?.weekly
            }
        }
    }
}

#Preview {
    PaywallView()
        .task {
            await UserViewModel.shared.loadOfferings()
        }
}
