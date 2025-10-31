//
//  OnboardingStep3View.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI
import RevenueCatUI

struct OnboardingStep3View: View {
    var body: some View {
        PaywallView()
    }
}

#Preview {
    OnboardingStep3View()
        .task {
            await UserViewModel.shared.loadOfferings()
        }
}
