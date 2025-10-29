//
//  OnboardingViewModel.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isCompleted: Bool = false
    
    @Published var steps: [AnyView] = [
        AnyView(OnboardingStep1View()),
        AnyView(OnboardingStep2View()),
        AnyView(OnboardingStep3View()),
        AnyView(OnboardingStep4View())
    ]

    let totalSteps = 4

    func nextStep() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
        } else {
            isCompleted = true
        }
    }

    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }

    func skipOnboarding() {
        isCompleted = true
    }

    var canGoBack: Bool {
        currentStep > 0
    }

    var isLastStep: Bool {
        currentStep == totalSteps - 1
    }
}
