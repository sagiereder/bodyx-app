//
//  BodyXApp.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI
import SwiftData
import RevenueCat

@main
struct BodyXApp: App {
    @ObservedObject private var userModel = UserViewModel.shared

    private var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        if Constants.isBillingActive {
            Purchases.logLevel = .info
            
            Purchases.configure(
                with: Configuration.Builder(withAPIKey: Constants.apiKey)
                    .with(storeKitVersion: .storeKit2)
                    .build()
            )
            
            Purchases.shared.attribution.enableAdServicesAttributionTokenCollection()
            
            Purchases.shared.delegate = PurchasesDelegateHandler.shared
        }
    }

    var body: some Scene {
        WindowGroup {
            if userModel.subscriptionActive {
                ContentView()
            } else {
                OnboardingView()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
