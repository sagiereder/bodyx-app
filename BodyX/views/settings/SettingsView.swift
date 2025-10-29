//
//  SettingsView.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//

import SwiftUI

struct SettingsView: View {
    @State private var showRestoreAlert = false
    @State private var isRestoring = false
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: restorePurchases) {
                        HStack {
                            Label("Restore Purchases", systemImage: "arrow.clockwise.circle.fill")
                                .foregroundColor(.blue)
                            
                            Spacer()
                            
                            if isRestoring {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isRestoring)
                } header: {
                    Text("Purchases")
                } footer: {
                    Text("Restore your previous purchases if you've reinstalled the app or switched devices.")
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Restore Complete", isPresented: $showRestoreAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your purchases have been restored successfully.")
            }
        }
    }
    
    private func restorePurchases() {
        isRestoring = true
        
        Task {
            // Simulate RevenueCat restore
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            
            // Replace with actual RevenueCat implementation:
            // Purchases.shared.restorePurchases { customerInfo, error in
            //     ...
            // }
            
            await MainActor.run {
                isRestoring = false
                showRestoreAlert = true
            }
        }
    }
}
